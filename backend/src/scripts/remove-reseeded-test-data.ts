import { connectDB } from '@/lib/database';
import mongoose from 'mongoose';

const KEEP_EMAILS = [
  'admin@labees.com',
  'fareedessamaljeldah@gmail.com',
  'marketfire@proton.me',
];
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
];

async function main() {
  if (!process.argv.includes('--apply')) {
    throw new Error('Pass --apply to remove automatically reseeded test data');
  }
  await connectDB();
  const db = mongoose.connection.db;
  if (!db) throw new Error('Database connection is unavailable');

  const users = await db
    .collection('users')
    .find({ email: { $nin: KEEP_EMAILS } })
    .project({ email: 1, role: 1 })
    .toArray();
  const removedCollections: Record<string, number> = {};
  for (const name of RESET_COLLECTIONS) {
    const result = await db.collection(name).deleteMany({});
    removedCollections[name] = result.deletedCount;
  }
  await db.collection('brands').updateMany({}, { $set: { members: [] } });
  const removedUsers = await db
    .collection('users')
    .deleteMany({ email: { $nin: KEEP_EMAILS } });

  console.log(
    JSON.stringify(
      {
        removedUsers: removedUsers.deletedCount,
        removedAccounts: users,
        removedCollections,
      },
      null,
      2
    )
  );
}

main()
  .catch(error => {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await mongoose.disconnect();
  });
