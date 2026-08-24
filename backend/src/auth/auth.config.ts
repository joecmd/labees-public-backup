import dotenv from 'dotenv';
dotenv.config();

export const authConfig = {
  jwt: {
    secret: process.env.JWT_SECRET || 'default_jwt_secret',
    expiresIn: process.env.JWT_EXPIRES_IN || '1h',
  },
  refreshToken: {
    secret: process.env.JWT_REFRESH_SECRET || 'default_refresh_secret',
    expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d',
  },
  hashing: {
    saltRounds: parseInt(process.env.SALT_ROUNDS || '10', 10),
  },
};
