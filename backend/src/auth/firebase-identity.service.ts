import ApiError from '@/shared/errors/api-error';

export type FirebaseIdentity = {
  localId?: string;
  email?: string;
  emailVerified?: boolean;
  phoneNumber?: string;
  displayName?: string;
  photoUrl?: string;
};

export function normalizeIdentityPhone(value?: string): string | undefined {
  return value?.replace(/[\s()-]/g, '');
}

export async function lookupFirebaseIdentity(
  idToken: string
): Promise<FirebaseIdentity> {
  const apiKey = process.env.FIREBASE_WEB_API_KEY?.trim();
  if (!apiKey) {
    throw new ApiError('Identity verification is not configured', 503);
  }

  try {
    const response = await fetch(
      `https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${encodeURIComponent(apiKey)}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ idToken }),
      }
    );
    if (!response.ok) throw new Error('Firebase token lookup failed');
    const payload = (await response.json()) as { users?: FirebaseIdentity[] };
    const identity = payload.users?.[0];
    if (!identity?.localId) throw new Error('Firebase identity missing');
    return identity;
  } catch (error) {
    if (error instanceof ApiError) throw error;
    throw new ApiError('Verification is invalid or expired', 401);
  }
}
