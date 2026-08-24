import type { UploadReq } from '@shared/kernal/request.types';
import type { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import type { Request, Response } from 'express';
import { UserRoles } from '@/shared/constants/user';
import {
  createStoredFileReadStream,
  deleteFileById,
  getFileByPath,
  saveFile,
  saveFiles,
} from './file.service';

class FileController {
  async uploadFile(req: UploadReq & AuthenticatedRequest, res: Response) {
    if (!req.file) {
      return res.status(400).json({ message: 'No file uploaded' });
    }
    try {
      const result = await saveFile(req.file, undefined, req.user?.id);
      res.status(201).json(result);
    } catch (error) {
      res.status(500).json({ message: 'Failed to save file', error });
    }
  }

  async uploadFiles(req: AuthenticatedRequest, res: Response) {
    if (!req.files || !Array.isArray(req.files)) {
      return res.status(400).json({ message: 'No files uploaded' });
    }
    try {
      const results = await saveFiles(req.files, undefined, req.user?.id);
      res.status(201).json({ files: results });
    } catch (error) {
      res.status(500).json({ message: 'Failed to save files', error });
    }
  }

  async uploadSizeGuide(req: UploadReq, res: Response) {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'A size guide file is required.',
      });
    }

    try {
      const ownerId = (req as AuthenticatedRequest).user?.id;
      const result = await saveFile(req.file, 'size-guides', ownerId);
      return res.status(201).json(result);
    } catch (error) {
      return res.status(500).json({
        success: false,
        message: 'Failed to save size guide.',
        errors: [error instanceof Error ? error.message : 'Unknown error'],
      });
    }
  }

  async serveFile(req: Request, res: Response) {
    try {
      const { folder, filename } = req.params;
      if (!filename) {
        return res.status(400).json({ message: 'Filename is required' });
      }

      const relativePath = folder ? `${folder}/${filename}` : filename;

      const fileInfo = await getFileByPath(relativePath);
      if (!fileInfo) {
        return res.status(404).json({ message: 'File not found' });
      }

      res.setHeader('Content-Type', fileInfo.mimetype);
      res.setHeader('Cache-Control', 'public, max-age=31536000');

      const fileStream = createStoredFileReadStream(fileInfo.filePath);
      fileStream.pipe(res);
    } catch (error) {
      res.status(500).json({ message: 'Failed to serve file', error });
    }
  }

  async deleteFile(req: AuthenticatedRequest, res: Response) {
    try {
      const { fileId } = req.params;

      if (!fileId) {
        return res.status(400).json({ message: 'File ID is required' });
      }

      if (!req.user) {
        return res.status(401).json({ message: 'Authentication required' });
      }

      const canDeleteAny =
        req.user.role === UserRoles.ADMIN ||
        req.user.role === UserRoles.SUPER_ADMIN;
      const result = await deleteFileById(fileId, req.user.id, canDeleteAny);

      if (result === 'not_found') {
        return res.status(404).json({ message: 'File not found' });
      }
      if (result === 'forbidden') {
        return res.status(403).json({ message: 'File does not belong to you' });
      }

      res.status(200).json({
        message: 'File deleted successfully',
        fileId,
      });
    } catch (error) {
      res.status(500).json({ message: 'Failed to delete file', error });
    }
  }
}

export const fileController = new FileController();
