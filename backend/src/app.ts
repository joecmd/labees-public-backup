import '@/lib/swagger'; // Must be imported before routes to extend Zod
import { requestLoggingMiddleware } from '@/middlewares';
import apiRouter from '@/routes';
import { API_ROUTES } from '@/shared/constants';
import type { LocalizedRequest } from '@/types/express';
import cors from 'cors';
import express from 'express';
import swaggerUi from 'swagger-ui-express';
import { generateOpenApiDocument } from '@/lib/swagger';

const app = express();

// API responses are user-specific and must never be served as an empty
// `304 Not Modified` response.  Dio (and other API clients) need the JSON
// body on every request; a conditional 304 has no body and was being shown in
// the dashboard as `defaultError` when a vendor opened an order twice.
app.disable('etag');
app.use('/api', (_req, res, next) => {
  res.setHeader(
    'Cache-Control',
    'no-store, no-cache, must-revalidate, proxy-revalidate'
  );
  res.setHeader('Pragma', 'no-cache');
  res.setHeader('Expires', '0');
  next();
});

// Logging middleware (should be first)
app.use(requestLoggingMiddleware);

// Middleware
// Raised from the 100kb default: AI autofill sends product photos inline as
// base64 data URLs so "Generate" uploads nothing to storage.
app.use(express.json({ limit: '25mb' }));
app.use(express.urlencoded({ extended: true }));
app.use(cors());

// Serve uploaded files
import path from 'path';
import { localizationMiddleware } from './middlewares/localizatoin.middleware';
// Uploaded product images are public assets loaded cross-origin by the web
// dashboard (localhost:5555 / ngrok) via <img>/Image.network, which does a CORS
// check. express.static below doesn't run the cors() middleware reliably, so set
// permissive CORS headers explicitly on the file-serve mount. Safe: these are
// public product photos.
app.use('/api/v1/files/serve', (req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin');
  next();
});
app.use(
  '/api/v1/files/serve',
  express.static(path.resolve(process.cwd(), 'uploads'))
);

// Localization middleware (will be applied after i18n init in index.ts)
app.use(...localizationMiddleware);
app.get('/demo', (req: LocalizedRequest, res) => {
  res.json({
    msg: req.t('messages.created', { entity: 'User' }),
    locale: req.locale,
  });
});

// API Routes
app.use(API_ROUTES.BASE, apiRouter);

// Root endpoint
app.get('/', (req, res) => {
  res.status(200).json({
    message: 'Welcome to Labees API',
    version: '1.0.0',
    endpoints: {
      health: `${API_ROUTES.BASE}/health`,
      auth: `${API_ROUTES.BASE}${API_ROUTES.VERSION_1}${API_ROUTES.AUTH}`,
      docs: '/api-docs',
    },
  });
});

// Swagger Documentation
app.use(
  '/api-docs',
  swaggerUi.serve,
  swaggerUi.setup(generateOpenApiDocument(), {
    explorer: true,
    customSiteTitle: 'Labees API Documentation',
  })
);

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    status: 'error',
    message: `Route ${req.originalUrl} not found`,
    availableRoutes: {
      health: `${API_ROUTES.BASE}/health`,
      auth: `${API_ROUTES.BASE}${API_ROUTES.VERSION_1}${API_ROUTES.AUTH}`,
    },
  });
});

export { app };
