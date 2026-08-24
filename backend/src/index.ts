import dotenv from 'dotenv';
dotenv.config();

import { connectDB } from '@lib/database';
import { app } from './app';
import { appConfig } from './app.config';
import { startDeliveryMonitor, stopDeliveryMonitor } from './delivery';
import { initI18n } from './lib/i18n';
import logger from './lib/logger';
import { runSeeders } from './seeders/runner';

// In production, log environment variables for debugging
if (process.env.NODE_ENV === 'production') {
  console.log('=== Production Environment Debug ===');
  console.log('NODE_ENV:', process.env.NODE_ENV);
  console.log('PORT:', process.env.PORT);
  console.log('DB_URL:', process.env.DB_URL ? '[SET]' : '[NOT SET]');
  console.log('JWT_SECRET:', process.env.JWT_SECRET ? '[SET]' : '[NOT SET]');
  console.log('=====================================');
}

async function startServer() {
  try {
    logger.info('Starting Labees API server...');

    // Connect to database
    logger.info('Connecting to database...');
    await connectDB();
    logger.info('✓ Database connected successfully');

    // Seed data is an explicit development/bootstrap action. Running it on
    // every Cloud Run cold start silently recreated deleted test users,
    // orders, reviews and notifications in production.
    if (process.env.RUN_SEEDERS === 'true') {
      logger.info('RUN_SEEDERS=true; running database seeders...');
      await runSeeders();
      logger.info('✓ Database seeders completed');
    } else {
      logger.info('Database seeders skipped (set RUN_SEEDERS=true explicitly)');
    }

    // Initialize i18n
    logger.info('Initializing i18n...');
    await initI18n();
    logger.info('✓ i18n initialized successfully');

    startDeliveryMonitor();

    // Start HTTP server
    const port = Number(appConfig.port);
    const server = app.listen(port, '0.0.0.0', () => {
      logger.info(`✓ Server is running on port ${port}`);
      logger.info(
        `✓ Health check available at: http://localhost:${port}/api/v1/health`
      );
      logger.info(`✓ Environment: ${process.env.NODE_ENV || 'development'}`);
      logger.info('🚀 Labees API is ready to accept connections!');
    });

    // Graceful shutdown handlers
    const gracefulShutdown = (signal: string) => {
      logger.info(`${signal} received, starting graceful shutdown...`);
      stopDeliveryMonitor();

      server.close(err => {
        if (err) {
          logger.error({ err }, 'Error during server shutdown');
          process.exit(1);
        }

        logger.info('✓ HTTP server closed');
        logger.info('✓ Graceful shutdown completed');
        process.exit(0);
      });
    };

    process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
    process.on('SIGINT', () => gracefulShutdown('SIGINT'));

    // Handle uncaught exceptions
    process.on('uncaughtException', error => {
      logger.error({ err: error }, 'Uncaught exception occurred');
      process.exit(1);
    });

    process.on('unhandledRejection', (reason, promise) => {
      logger.error({ reason, promise }, 'Unhandled promise rejection');
      process.exit(1);
    });
  } catch (error) {
    logger.error({ err: error }, 'Failed to start server');
    process.exit(1);
  }
}

// Start the server
startServer();
