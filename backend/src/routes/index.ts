import { API_ROUTES } from '@/shared/constants';
import { Router } from 'express';
import v1Router from './v1';

const apiRouter = Router();

// Mount version-specific routes
apiRouter.use(API_ROUTES.VERSION_1, v1Router);

// Health check endpoint with comprehensive status
apiRouter.get('/health', async (req, res) => {
  try {
    const startTime = Date.now();

    // Check database connection
    let dbStatus = 'unknown';
    let dbLatency = 0;

    try {
      const mongoose = await import('mongoose');
      const dbStart = Date.now();

      if (mongoose.default.connection.readyState === 1) {
        // Test with a simple operation
        await mongoose.default.connection.db?.admin().ping();
        dbLatency = Date.now() - dbStart;
        dbStatus = 'connected';
      } else {
        dbStatus = 'disconnected';
      }
    } catch (error) {
      dbStatus = 'error';
      console.warn('Health check DB error:', error);
    }

    const totalLatency = Date.now() - startTime;

    const healthData = {
      status: 'success',
      message: 'API is running',
      timestamp: new Date().toISOString(),
      version: '0.1.0',
      uptime: process.uptime(),
      uptimeInDays: Math.floor(process.uptime() / 86400),
      environment: process.env.NODE_ENV || 'development',
      database: {
        status: dbStatus,
        latency: `${dbLatency}ms`,
      },
      system: {
        memory: {
          used: Math.round(process.memoryUsage().heapUsed / 1024 / 1024),
          total: Math.round(process.memoryUsage().heapTotal / 1024 / 1024),
        },
        nodejs: process.version,
        platform: process.platform,
      },
      latency: `${totalLatency}ms`,
    };

    // Return 503 if database is not connected
    const statusCode = dbStatus === 'connected' ? 200 : 503;

    res.status(statusCode).json(healthData);
  } catch (error) {
    console.error('Health check failed:', error);
    res.status(503).json({
      status: 'error',
      message: 'Health check failed',
      timestamp: new Date().toISOString(),
      error: error instanceof Error ? error.message : 'Unknown error',
    });
  }
});

export default apiRouter;
