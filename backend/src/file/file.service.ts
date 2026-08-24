import { FileModel } from '@/entities';
import { applicationDefault, getApps, initializeApp } from 'firebase-admin/app';
import { getStorage } from 'firebase-admin/storage';
import fs from 'fs/promises';
import fsSync from 'fs';
import { Types } from 'mongoose';
import path from 'path';
import type { Readable } from 'stream';
import { File } from './file.types';

const UPLOAD_DIR = path.resolve(__dirname, '../../uploads');
const STORAGE_BUCKET = process.env.FILE_STORAGE_BUCKET?.trim();

function getBucket() {
  if (!STORAGE_BUCKET) return null;
  const app =
    getApps()[0] ??
    initializeApp({
      credential: applicationDefault(),
      storageBucket: STORAGE_BUCKET,
    });
  return getStorage(app).bucket(STORAGE_BUCKET);
}

function cloudPath(relativePath: string) {
  return STORAGE_BUCKET ? `gs://${STORAGE_BUCKET}/${relativePath}` : null;
}

export async function saveFile(
  file: File,
  subDir?: string,
  ownerId?: string
): Promise<{ id: string; url: string }> {
  const uploadPath = subDir ? path.join(UPLOAD_DIR, subDir) : UPLOAD_DIR;
  await fs.mkdir(uploadPath, { recursive: true });
  const ext = path.extname(file.originalname);

  // Generate a temporary ID for filename
  const tempId = new Types.ObjectId();
  const filename = `${tempId}${ext}`;
  const filepath = path.join(uploadPath, filename);

  // Create the stable API URL before choosing the backing storage.
  const relativePath = subDir ? `${subDir}/${filename}` : filename;
  const bucket = getBucket();
  const storedPath = cloudPath(relativePath) ?? filepath;

  if (bucket) {
    await bucket.file(relativePath).save(file.buffer, {
      contentType: file.mimetype,
      resumable: false,
      metadata: {
        cacheControl: 'public, max-age=31536000, immutable',
      },
    });
  } else {
    // Local development fallback. Cloud Run sets FILE_STORAGE_BUCKET and never
    // relies on its temporary container filesystem.
    await fs.writeFile(filepath, file.buffer);
  }

  const fileUrl = `${process.env.API_URL}/api/v1/files/serve/${relativePath}`;

  // Then save to MongoDB with the correct path
  const fileDoc = new FileModel({
    _id: tempId,
    originalname: file.originalname,
    mimetype: file.mimetype,
    size: file.size,
    path: storedPath,
    url: fileUrl,
    owner: ownerId ? new Types.ObjectId(ownerId) : undefined,
  });

  const savedDoc = await fileDoc.save();
  return {
    id: (savedDoc._id as Types.ObjectId).toString(),
    url: fileUrl,
  };
}

export async function saveFiles(
  files: File[],
  subDir?: string,
  ownerId?: string
): Promise<{ id: string; url: string }[]> {
  return Promise.all(files.map(file => saveFile(file, subDir, ownerId)));
}

export async function getFileByPath(
  relativePath: string
): Promise<{ filePath: string; mimetype: string } | null> {
  try {
    const localPath = path.join(UPLOAD_DIR, relativePath);
    const gcsPath = cloudPath(relativePath);
    const paths = [localPath, gcsPath].filter(
      (value): value is string => !!value
    );
    const fileDoc = await FileModel.findOne({ path: { $in: paths } });
    if (!fileDoc) return null;

    if (fileDoc.path.startsWith('gs://')) {
      const bucket = getBucket();
      if (!bucket) return null;
      const [exists] = await bucket.file(relativePath).exists();
      if (!exists) return null;
    } else {
      await fs.access(fileDoc.path);
    }

    return {
      filePath: fileDoc.path,
      mimetype: fileDoc.mimetype || 'application/octet-stream',
    };
  } catch {
    return null;
  }
}

export function createStoredFileReadStream(filePath: string): Readable {
  if (!filePath.startsWith('gs://')) {
    return fsSync.createReadStream(filePath);
  }
  const bucket = getBucket();
  if (!bucket || !STORAGE_BUCKET) {
    throw new Error('Cloud file storage is not configured');
  }
  const prefix = `gs://${STORAGE_BUCKET}/`;
  if (!filePath.startsWith(prefix)) {
    throw new Error('Cloud file belongs to an unexpected bucket');
  }
  return bucket.file(filePath.slice(prefix.length)).createReadStream();
}

export type DeleteFileResult = 'deleted' | 'not_found' | 'forbidden';

export async function deleteFileById(
  fileId: string,
  requesterId: string,
  canDeleteAny = false
): Promise<DeleteFileResult> {
  try {
    // Find the file in database
    const fileDoc = await FileModel.findById(fileId);
    if (!fileDoc) {
      return 'not_found';
    }

    if (
      !canDeleteAny &&
      (!fileDoc.owner || fileDoc.owner.toString() !== requesterId)
    ) {
      return 'forbidden';
    }

    // Delete file from its backing store.
    try {
      if (fileDoc.path.startsWith('gs://')) {
        const bucket = getBucket();
        if (!bucket || !STORAGE_BUCKET) {
          throw new Error('Cloud file storage is not configured');
        }
        const prefix = `gs://${STORAGE_BUCKET}/`;
        if (!fileDoc.path.startsWith(prefix)) {
          throw new Error('Cloud file belongs to an unexpected bucket');
        }
        await bucket
          .file(fileDoc.path.slice(prefix.length))
          .delete({ ignoreNotFound: true });
      } else {
        await fs.unlink(fileDoc.path);
      }
    } catch (fsError) {
      // File might not exist on disk, but we'll still remove from DB
      console.warn(`File not found on disk: ${fileDoc.path}`, fsError);
    }

    // Remove from database
    await FileModel.findByIdAndDelete(fileId);
    return 'deleted';
  } catch (error) {
    console.error('Error deleting file:', error);
    return 'not_found';
  }
}
