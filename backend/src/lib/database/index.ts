import { appConfig } from '@/app.config';
import logger from '@/lib/logger';
import mongoose from 'mongoose';

const connectDB = async () => {
  logger.info('Connecting to DB');
  try {
    await mongoose.connect(appConfig.db.url);
    logger.info('Connected to DB');
  } catch (error) {
    logger.error({ err: error }, 'Error connecting to DB');
    throw error;
  }
};

export { connectDB };
