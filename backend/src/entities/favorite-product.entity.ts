import mongoose from 'mongoose';

export type FavoriteProduct = {
  id: string;
  user: mongoose.Types.ObjectId;
  product: mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
};

const favoriteProductSchema = new mongoose.Schema<FavoriteProduct>(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    product: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Product',
      required: true,
      index: true,
    },
  },
  {
    timestamps: true,
  }
);

favoriteProductSchema.index({ user: 1, product: 1 }, { unique: true });
favoriteProductSchema.index({ user: 1, createdAt: -1 });

export const FavoriteProductModel = mongoose.model<FavoriteProduct>(
  'FavoriteProduct',
  favoriteProductSchema
);
