import { NextFunction, Request, Response } from 'express';
import { ZodError, ZodTypeAny } from 'zod';

/**
 * Validate request body using Zod schema
 */
export const validateBody =
  (zodSchema: ZodTypeAny) =>
  (req: Request, res: Response, next: NextFunction) => {
    try {
      // Check if body exists
      if (!req.body || Object.keys(req.body).length === 0) {
        return res.status(422).json({
          success: false,
          error: {
            type: 'validation_error',
            message: 'Request body is required',
            details: [
              {
                field: 'request_body',
                message:
                  'Please provide a JSON request body with the required fields',
                code: 'missing_body',
                expected: 'object',
                received: typeof req.body,
              },
            ],
          },
          meta: {
            timestamp: new Date().toISOString(),
            total_errors: 1,
            request_id: req.headers['x-request-id'] || 'unknown',
          },
        });
      }

      req.body = zodSchema.parse(req.body) as any;
      next();
    } catch (error: any) {
      if (error instanceof ZodError) {
        // Format Zod validation errors nicely
        const formattedErrors = error.issues.map((err: any) => {
          let field = err.path.length > 0 ? err.path.join('.') : 'request_body';
          let message = err.message;

          // Customize common error messages for better UX
          if (err.code === 'invalid_type') {
            if (err.expected === 'object' && err.received === 'undefined') {
              field = 'request_body';
              message = 'Request body is required and cannot be empty';
            } else if (
              err.expected === 'string' &&
              err.received === 'undefined'
            ) {
              message = `${field} is required`;
            } else if (err.expected === 'string' && err.received === 'number') {
              message = `${field} must be a text value, not a number`;
            } else if (err.expected === 'number' && err.received === 'string') {
              message = `${field} must be a number, not text`;
            } else {
              message = `${field} must be ${err.expected}, received ${err.received}`;
            }
          } else if (err.code === 'too_small') {
            if (err.type === 'string') {
              message = `${field} must be at least ${err.minimum} characters long`;
            } else if (err.type === 'number') {
              message = `${field} must be at least ${err.minimum}`;
            }
          } else if (err.code === 'too_big') {
            if (err.type === 'string') {
              message = `${field} must be no more than ${err.maximum} characters long`;
            } else if (err.type === 'number') {
              message = `${field} must be no more than ${err.maximum}`;
            }
          } else if (err.code === 'invalid_string') {
            if (err.validation === 'email') {
              message = `${field} must be a valid email address`;
            } else if (err.validation === 'url') {
              message = `${field} must be a valid URL`;
            }
          }

          return {
            field: field,
            message: message,
            code: err.code,
            ...(err.expected && { expected: err.expected }),
            ...(err.received && { received: err.received }),
          };
        });

        return res.status(422).json({
          success: false,
          error: {
            type: 'validation_error',
            message: 'The request contains invalid or missing data',
            details: formattedErrors,
          },
          meta: {
            timestamp: new Date().toISOString(),
            total_errors: formattedErrors.length,
            request_id: req.headers['x-request-id'] || 'unknown',
          },
        });
      }

      // Handle other types of errors
      return res.status(422).json({
        success: false,
        error: {
          type: 'validation_error',
          message: 'An unexpected validation error occurred',
          details: [
            {
              field: 'unknown',
              message: error.message || 'Unknown validation error occurred',
              code: 'unknown_error',
            },
          ],
        },
        meta: {
          timestamp: new Date().toISOString(),
          total_errors: 1,
          request_id: req.headers['x-request-id'] || 'unknown',
        },
      });
    }
  };

/**
 * Validate query parameters using Zod schema
 */
export const validateQuery =
  (zodSchema: ZodTypeAny) =>
  (req: Request, res: Response, next: NextFunction) => {
    try {
      const parsedQuery = zodSchema.parse(req.query) as Record<string, unknown>;
      const query = req.query as Record<string, unknown>;
      Object.keys(query).forEach(key => {
        delete query[key];
      });
      Object.assign(query, parsedQuery);
      next();
    } catch (error: any) {
      if (error instanceof ZodError) {
        const formattedErrors = error.issues.map((err: any) => ({
          field: err.path.length > 0 ? err.path.join('.') : 'query',
          message: err.message,
          code: err.code,
          received: err.received || undefined,
        }));

        return res.status(400).json({
          status: 'error',
          message: 'Query validation failed',
          errors: formattedErrors,
        });
      }

      return res.status(400).json({
        status: 'error',
        message: 'Query validation error',
        errors: [
          {
            field: 'query',
            message: error.message || 'Unknown query validation error',
            code: 'unknown_error',
          },
        ],
      });
    }
  };

/**
 * Validate route parameters using Zod schema
 */
export const validateParams =
  (zodSchema: ZodTypeAny) =>
  (req: Request, res: Response, next: NextFunction) => {
    try {
      const parsedParams = zodSchema.parse(req.params) as Record<
        string,
        unknown
      >;
      const params = req.params as Record<string, unknown>;
      Object.keys(params).forEach(key => {
        delete params[key];
      });
      Object.assign(params, parsedParams);
      next();
    } catch (error: any) {
      if (error instanceof ZodError) {
        const formattedErrors = error.issues.map((err: any) => ({
          field: err.path.length > 0 ? err.path.join('.') : 'params',
          message: err.message,
          code: err.code,
          received: err.received || undefined,
        }));

        return res.status(400).json({
          status: 'error',
          message: 'Parameter validation failed',
          errors: formattedErrors,
        });
      }

      return res.status(400).json({
        status: 'error',
        message: 'Parameter validation error',
        errors: [
          {
            field: 'params',
            message: error.message || 'Unknown parameter validation error',
            code: 'unknown_error',
          },
        ],
      });
    }
  };
