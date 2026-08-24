import assert from 'node:assert/strict';
import { afterEach, describe, it } from 'node:test';
import jwt from 'jsonwebtoken';
import { appConfig } from '@/app.config';
import { tokenService } from './token.service';
import type { JwtPayload } from './jwt.types';

const payload: JwtPayload = {
  id: '507f1f77bcf86cd799439011',
  email: 'token-test@labees.qa',
  fullName: 'Token Test',
  gender: 'female',
  role: 'customer',
};

const originalExpiry = appConfig.jwt.expiresIn;

afterEach(() => {
  appConfig.jwt.expiresIn = originalExpiry;
});

describe('TokenService', () => {
  it('adds the configured expiry to generated access tokens', () => {
    appConfig.jwt.expiresIn = '2h';

    const token = tokenService.generateToken(payload);
    const decoded = jwt.decode(token) as JwtPayload & {
      iat: number;
      exp: number;
    };

    assert.equal(decoded.exp - decoded.iat, 2 * 60 * 60);
  });

  it('reports an expired token as invalid', () => {
    const expired = jwt.sign(payload, appConfig.jwt.secret, { expiresIn: -1 });

    assert.deepEqual(tokenService.validateToken(expired), {
      valid: false,
      error: 'Token has expired',
    });
  });
});
