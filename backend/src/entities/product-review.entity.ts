import mongoose from 'mongoose';

export type ProductReview = {
  id: string;
  user: mongoose.Types.ObjectId;
  product: mongoose.Types.ObjectId;
  rating: number;
  title: string;
  comment: string;
  createdAt: Date;
  updatedAt: Date;
};

const productReviewSchema = new mongoose.Schema<ProductReview>(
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
    rating: {
      type: Number,
      required: true,
      min: 1,
      max: 5,
    },
    title: {
      type: String,
      required: true,
      trim: true,
      minlength: 1,
      maxlength: 120,
    },
    comment: {
      type: String,
      required: true,
      trim: true,
      minlength: 1,
      maxlength: 2000,
    },
  },
  {
    timestamps: true,
  }
);

productReviewSchema.index({ user: 1, product: 1 }, { unique: true });
productReviewSchema.index({ product: 1, createdAt: -1 });
productReviewSchema.index({ product: 1, rating: -1 });

export const ProductReviewModel = mongoose.model<ProductReview>(
  'ProductReview',
  productReviewSchema
);
