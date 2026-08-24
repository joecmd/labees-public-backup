import fs from 'fs';
import path from 'path';
import pino from 'pino';

// Ensure logs directory exists
const logsDir = path.join(process.cwd(), 'logs');
if (!fs.existsSync(logsDir)) {
  fs.mkdirSync(logsDir, { recursive: true });
}

// Create file paths for different log levels
const logFiles = {
  combined: path.join(logsDir, 'app.log'),
  error: path.join(logsDir, 'error.log'),
  access: path.join(logsDir, 'access.log'),
};

// Create transports for different environments
const createTransports = () => {
  const transports = [];

  // Console transport for development
  if (process.env.NODE_ENV !== 'production') {
    transports.push({
      target: 'pino-pretty',
      options: {
        colorize: true,
        translateTime: 'SYS:standard',
        ignore: 'pid,hostname',
      },
    });
  }

  // File transport for all logs
  transports.push({
    target: 'pino/file',
    options: {
      destination: logFiles.combined,
      sync: false,
    },
  });

  // Error-only file transport
  transports.push({
    target: 'pino/file',
    level: 'error',
    options: {
      destination: logFiles.error,
      sync: false,
    },
  });

  return transports;
};

const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  transport: {
    targets: createTransports(),
  },
  timestamp: pino.stdTimeFunctions.isoTime,
  base: {
    app: process.env.APP_NAME || 'LabeesAPI',
  },
  redact: [
    'req.headers.authorization',
    'req.headers.cookie',
    'res.headers["set-cookie"]',
    'password',
    'token',
  ],
});

// Create specialized loggers
export const accessLogger = logger.child({ component: 'access' });
export const errorLogger = logger.child({ component: 'error' });

// Helper functions for common logging patterns
export const logError = (error: Error, context?: object) => {
  errorLogger.error({
    error: {
      message: error.message,
      stack: error.stack,
      name: error.name,
    },
    ...context,
  });
};

export const logInfo = (message: string, context?: object) => {
  logger.info({
    message,
    ...context,
  });
};

export const logWarning = (message: string, context?: object) => {
  logger.warn({
    message,
    ...context,
  });
};

export const logDebug = (message: string, context?: object) => {
  logger.debug({
    message,
    ...context,
  });
};

export default logger;
