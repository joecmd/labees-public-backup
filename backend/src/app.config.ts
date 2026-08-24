import { AppConfig } from '@/types/config.types';

export const appConfig: AppConfig = {
  port: process.env.PORT !== undefined ? Number(process.env.PORT) : 3001,
  db: {
    url: process.env.DB_URL || 'mongodb://localhost:27017/labees',
  },
  jwt: {
    secret: process.env.JWT_SECRET || 'secret',
    expiresIn: process.env.JWT_EXPIRES_IN || '1d',
  },
  hashing: {
    saltRounds: parseInt(process.env.SALT_ROUNDS || '10', 10),
  },
};
