import type { Request } from 'express';

// Modern, type-safe base request type
export type Req<
  P extends Record<string, string> = Record<string, string>,
  ResBody = unknown,
  ReqBody = unknown,
  ReqQuery = Record<string, any>,
  Locals extends Record<string, unknown> = Record<string, unknown>,
> = Request<P, ResBody, ReqBody, ReqQuery, Locals>;

// File upload helpers
export type UploadReq = Request & { file?: Express.Multer.File };
export type UploadManyReq = Request & { files: Express.Multer.File[] };

// Focused aliases
export type ReqBase = Req;
export type ReqBody<T> = Req<Record<string, string>, unknown, T>;
export type ReqQuery<T extends Record<string, any>> = Req<
  Record<string, string>,
  unknown,
  unknown,
  T
>;
export type ReqParams<P extends Record<string, string>> = Req<P>;
