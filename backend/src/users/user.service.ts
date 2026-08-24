import { UserModel } from '@/entities/user.entity';
import ApiError from '@/shared/errors/api-error';
import { IUserService } from './user.interfaces';
import {
  GetUserProfileResponse,
  UpdateUserInfoRequest,
  UpdateUserInfoResponse,
  UserProfileResponse,
} from './user.models';

class UserService implements IUserService {
  async getUserProfile(userId: string): Promise<GetUserProfileResponse> {
    try {
      const user = await UserModel.findById(userId).select('-password');

      if (!user) {
        throw new ApiError('User not found', 404);
      }

      const userProfile: UserProfileResponse = {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        gender: user.gender,
        phoneNumber: user.phoneNumber,
        dob: user.dob,
        avatarUrl: user.avatarUrl,
        role: user.role,
        notificationPreferences: user.notificationPreferences,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
      };

      return { user: userProfile };
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to get user profile: ${errorMessage}`, 500);
    }
  }

  async updateUserInfo(
    userId: string,
    data: UpdateUserInfoRequest
  ): Promise<UpdateUserInfoResponse> {
    try {
      const updatedUser = await UserModel.findByIdAndUpdate(
        userId,
        { ...data, updatedAt: new Date() },
        { new: true, runValidators: true }
      ).select('-password');

      if (!updatedUser) {
        throw new ApiError('User not found', 404);
      }

      const userProfile: UserProfileResponse = {
        id: updatedUser.id,
        fullName: updatedUser.fullName,
        email: updatedUser.email,
        gender: updatedUser.gender,
        phoneNumber: updatedUser.phoneNumber,
        dob: updatedUser.dob,
        avatarUrl: updatedUser.avatarUrl,
        role: updatedUser.role,
        notificationPreferences: updatedUser.notificationPreferences,
        createdAt: updatedUser.createdAt,
        updatedAt: updatedUser.updatedAt,
      };

      return { user: userProfile };
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      throw new ApiError(`Failed to update user info: ${errorMessage}`, 500);
    }
  }
}

export const userService = new UserService();
