import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import { UserGender, UserRoles } from '@/shared/constants/user';

const vendorSeedData = [
  {
    fullName: 'Nadia Al-Fayed',
    email: 'nadia.vendor@example.com',
    password: 'Password123!',
    gender: UserGender.FEMALE,
    role: UserRoles.BRAND_OWNER,
    dob: new Date('1985-03-12'),
    phoneNumber: '0551001001',
  },
  {
    fullName: 'Khalid Mansour',
    email: 'khalid.vendor@example.com',
    password: 'Password123!',
    gender: UserGender.MALE,
    role: UserRoles.BRAND_OWNER,
    dob: new Date('1980-07-25'),
    phoneNumber: '0551002002',
  },
  {
    fullName: 'Layla Ibrahim',
    email: 'layla.vendor@example.com',
    password: 'Password123!',
    gender: UserGender.FEMALE,
    role: UserRoles.BRAND_OWNER,
    dob: new Date('1990-11-08'),
    phoneNumber: '0551003003',
  },
];

const memberSeedData = [
  {
    fullName: 'Tariq Nasser',
    email: 'tariq.member@example.com',
    password: 'Password123!',
    gender: UserGender.MALE,
    role: UserRoles.BRAND_MEMBER,
    dob: new Date('1993-06-14'),
    phoneNumber: '0552001001',
  },
  {
    fullName: 'Huda Salem',
    email: 'huda.member@example.com',
    password: 'Password123!',
    gender: UserGender.FEMALE,
    role: UserRoles.BRAND_MEMBER,
    dob: new Date('1996-01-20'),
    phoneNumber: '0552002002',
  },
];

export async function seedVendors(): Promise<void> {
  try {
    const existingOwners = await UserModel.countDocuments({
      role: UserRoles.BRAND_OWNER,
    });
    const existingMembers = await UserModel.countDocuments({
      role: UserRoles.BRAND_MEMBER,
    });

    if (existingOwners > 0 && existingMembers > 0) {
      logger.info('Vendors & members already exist, skipping seeding');
      return;
    }

    logger.info('Seeding vendors & brand members...');

    if (existingOwners === 0) {
      for (const vendor of vendorSeedData) {
        await UserModel.create(vendor);
      }
    }

    if (existingMembers === 0) {
      for (const member of memberSeedData) {
        await UserModel.create(member);
      }
    }

    logger.info('✓ Vendors & brand members seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed vendors: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
