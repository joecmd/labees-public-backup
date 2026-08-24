import mongoose from 'mongoose';

export const UserAuditActions = {
  SUSPENDED: 'suspended',
  REACTIVATED: 'reactivated',
  ROLE_CHANGED: 'role_changed',
  PROFILE_UPDATED: 'profile_updated',
  PASSWORD_RESET: 'password_reset',
} as const;

export type UserAuditAction =
  (typeof UserAuditActions)[keyof typeof UserAuditActions];

export type UserAudit = {
  user: mongoose.Types.ObjectId;
  actor: mongoose.Types.ObjectId;
  action: UserAuditAction;
  details?: Record<string, unknown>;
  createdAt: Date;
};

const userAuditSchema = new mongoose.Schema<UserAudit>(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    actor: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    action: {
      type: String,
      enum: Object.values(UserAuditActions),
      required: true,
    },
    details: { type: mongoose.Schema.Types.Mixed },
    createdAt: { type: Date, default: Date.now, index: true },
  },
  { versionKey: false }
);

userAuditSchema.index({ user: 1, createdAt: -1 });

export const UserAuditModel = mongoose.model<UserAudit>(
  'UserAudit',
  userAuditSchema
);
