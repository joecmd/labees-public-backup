import { BrandModel } from '@/entities/brand.entity';
import {
  VendorApplicationModel,
  VendorApplicationStatus,
} from '@/entities/vendor-application.entity';
import { UserModel } from '@/entities/user.entity';
import {
  DEFAULT_COMMISSION_PLAN,
  DEFAULT_COMMISSION_RATE,
} from '@/shared/constants/commission';
import { UserGender, UserRoles } from '@/shared/constants/user';
import ApiError from '@/shared/errors/api-error';
import { Types } from 'mongoose';
import {
  lookupFirebaseIdentity,
  normalizeIdentityPhone,
} from '@/auth/firebase-identity.service';
import { SubmitVendorApplicationRequest } from './vendor-application.validations';

class VendorApplicationService {
  async submit(data: SubmitVendorApplicationRequest) {
    const identity = await lookupFirebaseIdentity(data.firebaseIdToken);
    const email = data.email.toLowerCase();
    const phoneNumber = normalizeIdentityPhone(data.phoneNumber);

    if (data.verificationMethod === 'email') {
      if (!identity.emailVerified || identity.email?.toLowerCase() !== email) {
        throw new ApiError(
          'Verify this email address before submitting the application',
          403
        );
      }
    } else if (normalizeIdentityPhone(identity.phoneNumber) !== phoneNumber) {
      throw new ApiError(
        'Verified phone number does not match the application',
        403
      );
    }

    const duplicate = await UserModel.findOne({
      $or: [{ email }, ...(phoneNumber ? [{ phoneNumber }] : [])],
    }).lean();
    if (duplicate) {
      throw new ApiError(
        duplicate.accountStatus === 'pending'
          ? 'Your vendor application is already waiting for review'
          : 'An account already uses this email or phone number',
        409
      );
    }

    const user = await UserModel.create({
      fullName: data.fullName,
      email,
      phoneNumber,
      password: data.password,
      role: UserRoles.BRAND_OWNER,
      accountStatus: 'pending',
      gender: UserGender.MALE,
      dob: new Date('1990-01-01'),
    });

    try {
      const application = await VendorApplicationModel.create({
        user: user._id,
        fullName: data.fullName,
        email,
        phoneNumber,
        licenseNumber: data.licenseNumber,
        verificationMethod: data.verificationMethod,
        firebaseUid: identity.localId,
      });
      return { id: application.id, status: application.status };
    } catch (error) {
      await UserModel.deleteOne({ _id: user._id });
      throw error;
    }
  }

  async list() {
    const applications = await VendorApplicationModel.find({})
      .sort({ createdAt: -1 })
      .limit(200)
      .lean();
    return applications.map(application => ({
      id: application._id.toString(),
      userId: application.user.toString(),
      fullName: application.fullName,
      email: application.email,
      phoneNumber: application.phoneNumber,
      licenseNumber: application.licenseNumber,
      verificationMethod: application.verificationMethod,
      status: application.status,
      rejectionReason: application.rejectionReason,
      reviewedAt: application.reviewedAt,
      createdAt: application.createdAt,
    }));
  }

  async approve(applicationId: string, adminId: string) {
    const application = await VendorApplicationModel.findOne({
      _id: new Types.ObjectId(applicationId),
      status: VendorApplicationStatus.PENDING,
    });
    if (!application) throw new ApiError('Pending application not found', 404);

    const user = await UserModel.findById(application.user);
    if (!user) throw new ApiError('Applicant account not found', 404);

    let brand = await BrandModel.findOne({ owner: user._id });
    if (!brand) {
      const storeName = `${user.fullName}'s Brand`;
      brand = await BrandModel.create({
        name: {
          en: { name: storeName },
          ar: { name: storeName },
        },
        owner: user._id,
        contact: { phone: user.phoneNumber, email: user.email },
        location: { country: 'Qatar' },
        onboardingComplete: false,
        commissionPlan: DEFAULT_COMMISSION_PLAN,
        commissionRate: DEFAULT_COMMISSION_RATE,
        commissionHistory: [
          {
            plan: DEFAULT_COMMISSION_PLAN,
            rate: DEFAULT_COMMISSION_RATE,
            effectiveAt: new Date(),
            changedBy: new Types.ObjectId(adminId),
          },
        ],
      });
    }

    user.accountStatus = 'active';
    await user.save();
    application.status = VendorApplicationStatus.APPROVED;
    application.reviewedBy = new Types.ObjectId(adminId);
    application.reviewedAt = new Date();
    await application.save();
    return {
      id: application.id,
      status: application.status,
      brandId: brand.id,
    };
  }

  async reject(applicationId: string, adminId: string, reason?: string) {
    const application = await VendorApplicationModel.findOne({
      _id: new Types.ObjectId(applicationId),
      status: VendorApplicationStatus.PENDING,
    });
    if (!application) throw new ApiError('Pending application not found', 404);

    await UserModel.updateOne(
      { _id: application.user },
      { $set: { accountStatus: 'rejected' } }
    );
    application.status = VendorApplicationStatus.REJECTED;
    application.reviewedBy = new Types.ObjectId(adminId);
    application.reviewedAt = new Date();
    application.rejectionReason = reason;
    await application.save();
    return { id: application.id, status: application.status };
  }
}

export const vendorApplicationService = new VendorApplicationService();
