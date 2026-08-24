import { AddressModel } from '@/entities/address.entity';
import { UserModel } from '@/entities/user.entity';
import logger from '@/lib/logger';
import { UserRoles } from '@/shared/constants/user';

export async function seedAddresses(): Promise<void> {
  try {
    const existingAddresses = await AddressModel.countDocuments();
    if (existingAddresses > 0) {
      logger.info('Addresses already exist, skipping seeding');
      return;
    }

    logger.info('Seeding addresses...');

    const customers = await UserModel.find({ role: UserRoles.CUSTOMER });
    if (customers.length === 0) {
      throw new Error('No customers found. Please run customer seeder first.');
    }

    const addressTemplates = [
      {
        city: 'Cairo',
        street: '15 Tahrir Square',
        buildingNumber: '12A',
        floor: '3',
        isDefault: true,
      },
      {
        city: 'Alexandria',
        street: '42 Corniche Road',
        buildingNumber: '8',
        floor: '1',
        isDefault: false,
      },
      {
        city: 'Riyadh',
        street: '25 King Fahd Road',
        buildingNumber: '55',
        floor: '5',
        isDefault: true,
      },
      {
        city: 'Jeddah',
        street: '10 Prince Sultan Street',
        buildingNumber: '3B',
        floor: '2',
        isDefault: false,
      },
    ];

    const addressesToInsert = [];

    for (let i = 0; i < customers.length; i++) {
      const customer = customers[i];
      // Give each customer 1-2 addresses
      const primaryAddr = addressTemplates[i % addressTemplates.length];
      addressesToInsert.push({
        ...primaryAddr,
        user: customer._id,
        isDefault: true,
      });

      if (i % 2 === 0) {
        const secondaryAddr =
          addressTemplates[(i + 1) % addressTemplates.length];
        addressesToInsert.push({
          ...secondaryAddr,
          user: customer._id,
          isDefault: false,
        });
      }
    }

    await AddressModel.insertMany(addressesToInsert);

    logger.info('✓ Addresses seeded successfully');
  } catch (error) {
    logger.error(
      'Failed to seed addresses: ' +
        (error instanceof Error ? error.message : 'Unknown error')
    );
    throw error;
  }
}
