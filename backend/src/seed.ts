import dotenv from 'dotenv';
// Load environment variables before anything else
dotenv.config();

import mongoose from 'mongoose';
import { connectDB } from './lib/database';
import logger from './lib/logger';
import { runSeeders } from './seeders/runner';

async function seed() {
  try {
    logger.info('=== Starting Standalone Seeder ===');

    // Connect to database
    logger.info('Connecting to database...');
    await connectDB();
    logger.info('✓ Database connected successfully');

    // Run seeders
    logger.info('Running seeders...');
    await runSeeders();
    logger.info('✓ All seeders completed successfully');

    // Cleanup
    await mongoose.disconnect();
    logger.info('✓ Database disconnected');
    process.exit(0);
  } catch (error) {
    logger.error({ err: error }, 'Seeding failed');
    process.exit(1);
  }
}

// Run the seeder
seed();
