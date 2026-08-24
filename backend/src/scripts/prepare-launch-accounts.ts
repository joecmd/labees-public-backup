import { connectDB } from '@/lib/database';
import mongoose, { Types } from 'mongoose';

const RUN_KEY = 'prepare-launch-accounts-2026-07-30';
const KEEP_EMAILS = [
  'admin@labees.com',
  'fareedessamaljeldah@gmail.com',
  'marketfire@proton.me',
] as const;

const RESET_COLLECTIONS = [
  'addresses',
  'brandsettlements',
  'carts',
  'customerissues',
  'emailverifications',
  'fashioninteractions',
  'favoriteproducts',
  'followedbrands',
  'issues',
  'notifications',
  'orders',
  'passwordresets',
  'payments',
  'productreviews',
  'useraudits',
  'vendorapplications',
  'vendorinvitations',
] as const;

async function main() {
  const apply = process.argv.includes('--apply');
  await connectDB();
  const db = mongoose.connection.db;
  if (!db) throw new Error('Database connection is unavailable');

  const previousRun = await db.collection('maintenance_runs').findOne({
    key: RUN_KEY,
  });
  if (previousRun) {
    throw new Error(`Maintenance run ${RUN_KEY} was already applied`);
  }

  const keepUsers = await db
    .collection('users')
    .find({ email: { $in: [...KEEP_EMAILS] } })
    .project({ email: 1, role: 1 })
    .toArray();
  const found = new Set(keepUsers.map(user => user.email));
  const missing = KEEP_EMAILS.filter(email => !found.has(email));
  if (missing.length) {
    throw new Error(
      `Required keep accounts are missing: ${missing.join(', ')}`
    );
  }

  const fareed = keepUsers.find(
    user => user.email === 'fareedessamaljeldah@gmail.com'
  );
  if (!fareed) throw new Error('Fareed account was not found');
  const fareedId = new Types.ObjectId(fareed._id);
  const keepIds = keepUsers.map(user => new Types.ObjectId(user._id));
  const removedUsers = await db
    .collection('users')
    .find({ _id: { $nin: keepIds } })
    .project({ _id: 1, email: 1, role: 1 })
    .toArray();
  const removedIds = removedUsers.map(user => new Types.ObjectId(user._id));

  const fareedBrandIds = await db
    .collection('brands')
    .find({ owner: fareedId })
    .project({ _id: 1 })
    .toArray();
  if (!fareedBrandIds.length) {
    throw new Error('Fareed must own an original brand before migration');
  }

  const preview = {
    mode: apply ? 'apply' : 'dry-run',
    keepAccounts: keepUsers.map(user => ({
      email: user.email,
      role: user.role,
    })),
    removeAccounts: removedUsers.map(user => ({
      email: user.email,
      role: user.role,
    })),
    brandsToTransfer: await db.collection('brands').countDocuments({
      owner: { $ne: fareedId },
    }),
    productsToMarkShowcase: await db.collection('products').countDocuments({
      isShowcase: { $ne: true },
    }),
    filesToTransfer: removedIds.length
      ? await db
          .collection('files')
          .countDocuments({ owner: { $in: removedIds } })
      : 0,
    resetCollections: Object.fromEntries(
      await Promise.all(
        RESET_COLLECTIONS.map(async name => [
          name,
          await db.collection(name).countDocuments(),
        ])
      )
    ),
  };

  console.log(JSON.stringify(preview, null, 2));
  if (!apply) return;

  const session = await mongoose.startSession();
  try {
    await session.withTransaction(async () => {
      // Preserve the complete visual catalog but make the old identities
      // launch-only showcase brands owned by the one retained vendor account.
      await db.collection('brands').updateMany(
        { owner: { $ne: fareedId } },
        {
          $set: { owner: fareedId, isShowcase: true, members: [] },
          $unset: { commissionHistory: '' },
        },
        { session }
      );
      await db
        .collection('brands')
        .updateMany(
          { _id: { $in: fareedBrandIds.map(brand => brand._id) } },
          { $set: { isShowcase: false, members: [] } },
          { session }
        );

      // Every product present at this one-time migration is showcase content.
      // Product creation defaults isShowcase=false, which automatically flips
      // the public catalog to genuine vendor content later.
      await db
        .collection('products')
        .updateMany({}, { $set: { isShowcase: true } }, { session });

      // Product/banner files must stay alive after their original uploaders are
      // removed, so ownership moves to the retained vendor instead of deleting
      // file records or Cloud Storage objects.
      if (removedIds.length) {
        await db
          .collection('files')
          .updateMany(
            { owner: { $in: removedIds } },
            { $set: { owner: fareedId } },
            { session }
          );
      }

      for (const collection of RESET_COLLECTIONS) {
        await db.collection(collection).deleteMany({}, { session });
      }
      await db
        .collection('users')
        .deleteMany({ _id: { $nin: keepIds } }, { session });
      await db.collection('maintenance_runs').insertOne(
        {
          key: RUN_KEY,
          appliedAt: new Date(),
          keepEmails: [...KEEP_EMAILS],
          removedEmails: removedUsers.map(user => user.email),
          summary: preview,
        },
        { session }
      );
    });
  } finally {
    await session.endSession();
  }

  console.log(JSON.stringify({ applied: true, key: RUN_KEY }, null, 2));
}

main()
  .catch(error => {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await mongoose.disconnect();
  });
