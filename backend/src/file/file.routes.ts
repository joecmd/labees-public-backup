import { authenticate, validateParams } from '@/middlewares';
import type { NextFunction, Request, Response } from 'express';
import { Router } from 'express';
import multer from 'multer';
import { fileController } from './file.controller';
import { requireMultiFiles, requireSingleFile } from './file.middleware';
import {
  MAX_SIZE_GUIDE_BYTES,
  isAllowedSizeGuideMimeType,
} from './size-guide-upload.policy';
import { deleteFileParamsSchema } from './file.validations';
import { registry } from '@/lib/swagger';

const MAX_GENERAL_UPLOAD_BYTES = 25 * 1024 * 1024;
const GENERAL_UPLOAD_MIME_TYPES = new Set([
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/gif',
  'video/mp4',
  'video/webm',
]);

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: MAX_GENERAL_UPLOAD_BYTES, files: 20 },
  fileFilter: (_req, file, cb) => {
    if (!GENERAL_UPLOAD_MIME_TYPES.has(file.mimetype)) {
      const error = new Error(
        'Unsupported file type. Upload JPEG, PNG, WebP, GIF, MP4, or WebM.'
      ) as Error & { statusCode?: number };
      error.statusCode = 415;
      return cb(error);
    }
    cb(null, true);
  },
});
const router = Router();

const handleGeneralUploadError = (
  err: unknown,
  res: Response,
  next: NextFunction
) => {
  if (!err) return next();
  if (err instanceof multer.MulterError && err.code === 'LIMIT_FILE_SIZE') {
    return res.status(413).json({
      success: false,
      message: 'File exceeds the 25 MB upload limit.',
    });
  }
  const statusCode = (err as { statusCode?: number })?.statusCode ?? 400;
  return res.status(statusCode).json({
    success: false,
    message: err instanceof Error ? err.message : 'Invalid file upload.',
  });
};

const runSingleUpload = (req: Request, res: Response, next: NextFunction) =>
  upload.single('file')(req, res, err =>
    handleGeneralUploadError(err, res, next)
  );

const runMultiUpload = (req: Request, res: Response, next: NextFunction) =>
  upload.array('files')(req, res, err =>
    handleGeneralUploadError(err, res, next)
  );

const sizeGuideUpload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: MAX_SIZE_GUIDE_BYTES },
  fileFilter: (_req, file, cb) => {
    if (!isAllowedSizeGuideMimeType(file.mimetype)) {
      const error = new Error(
        'Unsupported size guide type. Upload a PDF, JPEG, PNG, or WebP file.'
      ) as Error & { statusCode?: number };
      error.statusCode = 415;
      return cb(error);
    }
    cb(null, true);
  },
});

const runSingleSizeGuideUpload = (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  sizeGuideUpload.single('file')(req, res, err => {
    if (!err) return next();

    if (err instanceof multer.MulterError && err.code === 'LIMIT_FILE_SIZE') {
      return res.status(413).json({
        success: false,
        message: 'Size guide exceeds the 10 MB limit.',
      });
    }

    const statusCode = (err as { statusCode?: number })?.statusCode ?? 400;
    return res.status(statusCode).json({
      success: false,
      message:
        err instanceof Error ? err.message : 'Invalid size guide upload.',
    });
  });
};

registry.registerPath({
  method: 'post',
  path: '/files/upload',
  tags: ['Files'],
  responses: { 200: { description: 'Success' } },
});
router.post(
  '/upload',
  authenticate,
  runSingleUpload,
  requireSingleFile,
  fileController.uploadFile
);
registry.registerPath({
  method: 'post',
  path: '/files/upload-many',
  tags: ['Files'],
  responses: { 200: { description: 'Success' } },
});
router.post(
  '/upload-many',
  authenticate,
  runMultiUpload,
  requireMultiFiles,
  fileController.uploadFiles
);

registry.registerPath({
  method: 'post',
  path: '/files/upload-size-guide',
  tags: ['Files'],
  responses: {
    201: { description: 'Size guide uploaded' },
    413: { description: 'File exceeds 10 MB' },
    415: { description: 'Unsupported file type' },
  },
});
router.post(
  '/upload-size-guide',
  authenticate,
  runSingleSizeGuideUpload,
  requireSingleFile,
  fileController.uploadSizeGuide
);

// Handle files with optional subfolder
registry.registerPath({
  method: 'get',
  path: '/files/serve/{filename}',
  tags: ['Files'],
  responses: { 200: { description: 'Success' } },
});
router.get('/serve/:filename', fileController.serveFile);
registry.registerPath({
  method: 'get',
  path: '/files/serve/{folder}/{filename}',
  tags: ['Files'],
  responses: { 200: { description: 'Success' } },
});
router.get('/serve/:folder/:filename', fileController.serveFile);

// Delete file by ID
registry.registerPath({
  method: 'delete',
  path: '/files/{fileId}',
  tags: ['Files'],
  responses: { 200: { description: 'Success' } },
});
router.delete(
  '/:fileId',
  authenticate,
  validateParams(deleteFileParamsSchema),
  fileController.deleteFile
);

export default router;
