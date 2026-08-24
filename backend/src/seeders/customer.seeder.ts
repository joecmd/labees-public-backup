import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import { UserGender, UserRoles } from '@/shared/constants/user';

const customerSeedData = [
  {
    fullName: 'Ahmed Ali',
    email: 'ahmed.customer@example.com',
    password: 'Password123!',
    gender: UserGender.MALE,
    role: UserRoles.CUSTOMER,
    dob: new Date('1992-05-15'),
    phoneNumber: '0501234567',
  },
  {
    fullName: 'Sara Ahmed',
    email: 'sara.customer@example.com',
    password: 'Password123!',
    gender: UserGender.FEMALE,
    role: UserRoles.CUSTOMER,
    dob: new Date('1995-08-22'),
    phoneNumber: '0507654321',
  },
  {
    fullName: 'Omar Hassan',
    email: 'omar.customer@example.com',
    password: 'Password123!',
    gender: UserGender.MALE,
    role: UserRoles.CUSTOMER,
    dob: new Date('1988-11-30'),
    phoneNumber: '0509876543',
  },
  {
    fullName: 'Fatima Naser',
    email: 'fatima.customer@example.com',
    password: 'Password123!',
    gender: UserGender.FEMALE,
    role: UserRoles.CUSTOMER,
    dob: new Date('1998-02-10'),
    phoneNumber: '0503456789',
  },
];

export async function seedCustomers(): Promise<void> {
  try {
    const existingCustomers = await UserModel.countDocuments({
      role: UserRoles.CUSTOMER,
    });
    if (existingCustomers > 0) {
      logger.info('Customers already exist, skipping seeding');
      return;
    }

    logger.info('Seeding customers...');

    for (const customer of customerSeedData) {
      await UserModel.create(customer);
    }

    logger.info('✓ Customers seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed customers: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
