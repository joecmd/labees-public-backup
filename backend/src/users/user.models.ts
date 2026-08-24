import { User } from '@/entities/user.entity';

// Request types
type UpdateUserInfoRequest = Partial<
  Pick<
    User,
    | 'fullName'
    | 'phoneNumber'
    | 'dob'
    | 'gender'
    | 'avatarUrl'
    | 'notificationPreferences'
  >
>;

// Response types
type UserProfileResponse = Pick<
  User,
  | 'id'
  | 'fullName'
  | 'email'
  | 'gender'
  | 'phoneNumber'
  | 'dob'
  | 'avatarUrl'
  | 'role'
  | 'notificationPreferences'
  | 'createdAt'
  | 'updatedAt'
>;

type GetUserProfileResponse = {
  user: UserProfileResponse;
};

type UpdateUserInfoResponse = {
  user: UserProfileResponse;
};

// Params types
type UserParamsRequest = {
  userId: string;
};

export type {
  GetUserProfileResponse,
  UpdateUserInfoRequest,
  UpdateUserInfoResponse,
  UserParamsRequest,
  UserProfileResponse,
};
