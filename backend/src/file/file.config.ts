import path from 'path';

export const fileConfig = {
  uploadDir:
    process.env.FILE_UPLOAD_DIR || path.resolve(__dirname, '../../../uploads'),
  maxSize: parseInt(process.env.FILE_MAX_SIZE || '10485760', 10), // 10 MB default
  allowedMimeTypes: ['image/jpeg', 'image/png', 'application/pdf'],
};
