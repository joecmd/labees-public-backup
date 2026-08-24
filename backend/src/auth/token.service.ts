import { appConfig } from '@/app.config';
import jwt from 'jsonwebtoken';
import { JwtPayload, JwtValidationResult } from './jwt.types';
class TokenService {
  generateToken(payload: JwtPayload): string {
    const token = jwt.sign(payload, appConfig.jwt.secret, {
      expiresIn: appConfig.jwt.expiresIn as jwt.SignOptions['expiresIn'],
    });
    return token;
  }

  validateToken(token: string): JwtValidationResult {
    try {
      const payload = jwt.verify(token, appConfig.jwt.secret) as JwtPayload;
      return { valid: true, payload };
    } catch (error) {
      if (error instanceof jwt.JsonWebTokenError) {
        if (error instanceof jwt.TokenExpiredError) {
          return { valid: false, error: 'Token has expired' };
        }
        return { valid: false, error: 'Invalid token' };
      }
      return { valid: false, error: 'Token validation failed' };
    }
  }
}

export const tokenService = new TokenService();
