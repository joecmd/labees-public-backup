export type JwtPayload = {
  id: string;
  email: string;
  fullName: string;
  gender: string;
  role: string;
};

export type JwtValidationResult = {
  valid: boolean;
  payload?: JwtPayload;
  error?: string;
};
