import dotenv from 'dotenv';
dotenv.config();

import { UserModel } from '@/entities/';
import mongoose from 'mongoose';
import { UserGender, UserRoles } from '../shared/constants';

export async function seedAdmin() {
  const { ADMIN_EMAIL, ADMIN_PASSWORD, DB_URL } = process.env;

  if (!ADMIN_EMAIL || !ADMIN_PASSWORD || !DB_URL) {
    console.error('Missing ADMIN_EMAIL, ADMIN_PASSWORD, or DB_URL in .env');
    process.exit(1);
  }

  // Only connect if not already connected (supports both standalone & runner usage)
  const isConnected = mongoose.connection.readyState === 1;
  if (!isConnected) {
    await mongoose.connect(DB_URL);
  }

  const existing = await UserModel.findOne({ email: ADMIN_EMAIL });
  if (existing) {
    console.log('Admin user already exists.');
    if (!isConnected) await mongoose.disconnect();
    return;
  }

  await UserModel.create({
    fullName: 'Admin',
    email: ADMIN_EMAIL,
    password: ADMIN_PASSWORD,
    role: UserRoles.ADMIN,
    gender: UserGender.MALE,
    dob: new Date('1990-01-01'),
    phoneNumber: '0000000000',
  });

  console.log('Admin user created successfully.');
  // Only disconnect if we were the ones who connected
  if (!isConnected) await mongoose.disconnect();
}
