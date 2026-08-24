import type { UploadManyReq, UploadReq } from '@shared/kernal/request.types';
import type { NextFunction, Request, Response } from 'express';

export function requireSingleFile(
  req: Request,
  res: Response,
  next: NextFunction
): asserts req is UploadReq {
  if (!('file' in req) || !req.file) {
    res.status(400).json({ message: 'file is required' });
    return;
  }
  next();
}

export function requireMultiFiles(
  req: Request,
  res: Response,
  next: NextFunction
): asserts req is UploadManyReq {
  if (
    !('files' in req) ||
    !Array.isArray(req.files) ||
    req.files.length === 0
  ) {
    res.status(400).json({ message: 'files are required' });
    return;
  }
  next();
}
