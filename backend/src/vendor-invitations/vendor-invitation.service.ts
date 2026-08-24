import {
  VendorInvitationModel,
  VendorInvitationStatus,
} from '@/entities/vendor-invitation.entity';
import { UserModel } from '@/entities/user.entity';
import { BrandModel } from '@/entities/brand.entity';
import {
  DEFAULT_COMMISSION_PLAN,
  DEFAULT_COMMISSION_RATE,
} from '@/shared/constants/commission';
import { UserGender, UserRoles } from '@/shared/constants/user';
import ApiError from '@/shared/errors/api-error';
import { createHash, randomBytes } from 'crypto';
import { Types } from 'mongoose';
import {
  ClaimVendorInvitationRequest,
  CreateVendorInvitationRequest,
} from './vendor-invitation.validations';

const INVITATION_TTL_MS = 48 * 60 * 60 * 1000;
const DEFAULT_PRODUCTION_PUBLIC_APP_URL = 'https://portal.labees.qa';

export function normalizePhoneNumber(value: string): string {
  return value.replace(/[\s()-]/g, '');
}

export function getPublicAppUrl(env: NodeJS.ProcessEnv = process.env): string {
  const configuredUrl = env.PUBLIC_APP_URL?.trim();
  const fallbackUrl =
    env.NODE_ENV === 'production'
      ? DEFAULT_PRODUCTION_PUBLIC_APP_URL
      : (env.API_URL?.trim() ?? '');
  return (configuredUrl || fallbackUrl).replace(/\/$/, '');
}

function hashToken(value: string): string {
  return createHash('sha256').update(value).digest('hex');
}

async function verifiedFirebasePhone(idToken: string): Promise<string> {
  const apiKey = process.env.FIREBASE_WEB_API_KEY?.trim();
  if (!apiKey) {
    throw new ApiError('Phone verification is not configured', 503);
  }
  try {
    // accounts:lookup validates the Firebase ID token server-side and returns
    // only the Firebase account represented by that token. The web API key is
    // a public project identifier; the ID token is the authentication proof.
    const response = await fetch(
      `https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${encodeURIComponent(apiKey)}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ idToken }),
      }
    );
    if (!response.ok) throw new Error('Firebase token lookup failed');
    const payload = (await response.json()) as {
      users?: Array<{ phoneNumber?: string }>;
    };
    const phoneNumber = payload.users?.[0]?.phoneNumber;
    if (!phoneNumber) throw new Error('Firebase account has no verified phone');
    return phoneNumber;
  } catch {
    throw new ApiError('Phone verification is invalid or expired', 401);
  }
}

class VendorInvitationService {
  async list() {
    const invitations = await VendorInvitationModel.find({})
      .sort({ createdAt: -1 })
      .limit(100)
      .lean();
    return invitations.map(invitation => ({
      id: invitation._id.toString(),
      fullName: invitation.fullName,
      email: invitation.email,
      phoneNumber: invitation.phoneNumber,
      status: invitation.status,
      expiresAt: invitation.expiresAt,
      claimedAt: invitation.claimedAt,
      createdAt: invitation.createdAt,
    }));
  }

  async create(data: CreateVendorInvitationRequest, adminId: string) {
    const email = data.email.toLowerCase();
    const phoneNumber = normalizePhoneNumber(data.phoneNumber);
    const existingUser = await UserModel.findOne({
      $or: [{ email }, { phoneNumber }],
    }).lean();
    if (existingUser) {
      throw new ApiError(
        'An account already uses this email or phone number',
        409
      );
    }

    await VendorInvitationModel.updateMany(
      {
        status: VendorInvitationStatus.PENDING,
        $or: [{ email }, { phoneNumber }],
      },
      { $set: { status: VendorInvitationStatus.REVOKED } }
    );

    const token = randomBytes(32).toString('base64url');
    const expiresAt = new Date(Date.now() + INVITATION_TTL_MS);
    const invitation = await VendorInvitationModel.create({
      fullName: data.fullName.trim(),
      email,
      phoneNumber,
      tokenHash: hashToken(token),
      status: VendorInvitationStatus.PENDING,
      expiresAt,
      createdBy: new Types.ObjectId(adminId),
    });
    // API_URL is the API origin and may point at a Firebase fallback hostname.
    // Invitation links should use the branded portal origin instead.
    const publicRoot = getPublicAppUrl();
    return {
      id: invitation.id,
      fullName: invitation.fullName,
      email: invitation.email,
      phoneNumber: invitation.phoneNumber,
      expiresAt,
      // Flutter Web currently uses the default hash URL strategy. Putting the
      // route before the hash loads the app shell and then redirects to login.
      activationUrl: `${publicRoot}/#/vendor-invite?token=${encodeURIComponent(token)}`,
    };
  }

  async getPublic(token: string) {
    const invitation = await this.getPending(token);
    return {
      fullName: invitation.fullName,
      phoneNumber: invitation.phoneNumber,
      email: invitation.email,
      expiresAt: invitation.expiresAt,
    };
  }

  async revoke(invitationId: string) {
    const invitation = await VendorInvitationModel.findOneAndUpdate(
      {
        _id: new Types.ObjectId(invitationId),
        status: VendorInvitationStatus.PENDING,
      },
      { $set: { status: VendorInvitationStatus.REVOKED } },
      { new: true }
    );
    if (!invitation) {
      throw new ApiError('Pending invitation not found', 404);
    }
    return { id: invitation.id, status: invitation.status };
  }

  async claim(token: string, data: ClaimVendorInvitationRequest) {
    const invitation = await this.getPending(token);
    if (data.email.toLowerCase() !== invitation.email) {
      throw new ApiError('Email must match the invited email address', 422);
    }

    const verifiedPhone = normalizePhoneNumber(
      await verifiedFirebasePhone(data.firebaseIdToken)
    );
    if (!verifiedPhone || verifiedPhone !== invitation.phoneNumber) {
      throw new ApiError(
        'Verified phone number does not match this invitation',
        403
      );
    }

    const existingUser = await UserModel.findOne({
      $or: [
        { email: invitation.email },
        { phoneNumber: invitation.phoneNumber },
      ],
    }).lean();
    if (existingUser) {
      throw new ApiError('This vendor account has already been activated', 409);
    }

    const user = await UserModel.create({
      fullName: invitation.fullName,
      email: invitation.email,
      phoneNumber: invitation.phoneNumber,
      password: data.password,
      role: UserRoles.BRAND_OWNER,
      accountStatus: 'active',
      // These legacy fields remain editable in profile; they are not identity
      // proof and should not block a phone-first invitation.
      gender: UserGender.MALE,
      dob: new Date('1990-01-01'),
    });

    try {
      // A brand_owner without a Brand cannot enter the vendor dashboard. Give
      // every activated invitation an editable starter store so first login is
      // immediately usable; the vendor completes its public details/settings.
      const storeName = `${invitation.fullName} Store`;
      await BrandModel.create({
        name: {
          en: { name: storeName },
          ar: { name: storeName },
        },
        owner: user._id,
        contact: {
          phone: invitation.phoneNumber,
          email: invitation.email,
        },
        location: { country: 'Qatar' },
        onboardingComplete: false,
        commissionPlan: DEFAULT_COMMISSION_PLAN,
        commissionRate: DEFAULT_COMMISSION_RATE,
        commissionHistory: [
          {
            plan: DEFAULT_COMMISSION_PLAN,
            rate: DEFAULT_COMMISSION_RATE,
            effectiveAt: new Date(),
            changedBy: invitation.createdBy,
          },
        ],
      });
    } catch (error) {
      // Do not leave an unusable half-activated vendor when store creation
      // fails. The invitation remains pending and can be retried safely.
      await UserModel.deleteOne({ _id: user._id });
      throw error;
    }

    invitation.status = VendorInvitationStatus.CLAIMED;
    invitation.claimedBy = user._id;
    invitation.claimedAt = new Date();
    await invitation.save();

    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        phoneNumber: user.phoneNumber,
        role: user.role,
      },
    };
  }

  private async getPending(token: string) {
    const invitation = await VendorInvitationModel.findOne({
      tokenHash: hashToken(token),
      status: VendorInvitationStatus.PENDING,
      expiresAt: { $gt: new Date() },
    });
    if (!invitation) {
      throw new ApiError(
        'Invitation is invalid, expired, or already used',
        404
      );
    }
    return invitation;
  }
}

export const vendorInvitationService = new VendorInvitationService();
