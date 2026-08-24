import mongoose from 'mongoose';

export type FollowedBrand = {
  id: string;
  user: mongoose.Types.ObjectId;
  brand: mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
};

const followedBrandSchema = new mongoose.Schema<FollowedBrand>(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    brand: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Brand',
      required: true,
      index: true,
    },
  },
  {
    timestamps: true,
  }
);

followedBrandSchema.index({ user: 1, brand: 1 }, { unique: true });
followedBrandSchema.index({ user: 1, createdAt: -1 });

export const FollowedBrandModel = mongoose.model<FollowedBrand>(
  'FollowedBrand',
  followedBrandSchema
);
