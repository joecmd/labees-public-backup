import dotenv from 'dotenv';
// Load environment variables before anything else
dotenv.config();

import mongoose from 'mongoose';
import { connectDB } from './lib/database';
import logger from './lib/logger';
import { runSeeders } from './seeders/runner';

/**
 * DESTRUCTIVE catalogue reset. Drops the catalogue + transactional collections
 * (which reference products) and re-runs the seeders with the fresh Pexels
 * data. Users / vendors / admin are intentionally KEPT so existing logins keep
 * working.
 *
 * Guarded: only runs when RESEED=1 to avoid an accidental wipe.
 *   RESEED=1 pnpm reseed
 */
const COLLECTIONS_TO_DROP = [
  'products',
  'brands',
  'banners',
  'categories',
  'favoriteproducts',
  'followedbrands',
  'orders',
  'productreviews',
  'notifications',
];

async function reseed() {
  if (process.env.RESEED !== '1') {
    logger.error(
      'Refusing to reseed without RESEED=1 (this drops catalogue + orders). ' +
        'Run:  RESEED=1 pnpm reseed'
    );
    process.exit(1);
  }

  try {
    logger.info('=== Catalogue RESEED (destructive) ===');
    await connectDB();
    logger.info('✓ Database connected');

    const db = mongoose.connection.db;
    if (!db) throw new Error('No database handle after connect');

    const existing = await db.listCollections().toArray();
    const existingNames = new Set(existing.map(c => c.name));

    for (const name of COLLECTIONS_TO_DROP) {
      if (existingNames.has(name)) {
        await db.collection(name).drop();
        logger.info(`Dropped collection: ${name}`);
      } else {
        logger.info(`Skip (absent): ${name}`);
      }
    }

    logger.info('Re-running seeders...');
    await runSeeders();
    logger.info('✓ Reseed complete');

    await mongoose.disconnect();
    process.exit(0);
  } catch (error) {
    logger.error({ err: error }, 'Reseed failed');
    process.exit(1);
  }
}

reseed();
