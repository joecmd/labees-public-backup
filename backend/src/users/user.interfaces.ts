import type {
  GetUserProfileResponse,
  UpdateUserInfoRequest,
  UpdateUserInfoResponse,
} from './user.models';

export interface IUserService {
  getUserProfile(userId: string): Promise<GetUserProfileResponse>;
  updateUserInfo(
    userId: string,
    data: UpdateUserInfoRequest
  ): Promise<UpdateUserInfoResponse>;
}
