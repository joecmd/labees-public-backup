import { Response } from 'express';

// Generic base response type for all cases
export type Res<
  ResBody = any,
  Locals extends Record<string, any> = Record<string, any>,
> = Response<ResBody, Locals>;

// Usage examples:

// Common aliases for simplicity
export type ResBase = Res;
export type ResWithBody<Body> = Res<Body>;
