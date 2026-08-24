import mongoose from 'mongoose';
import { IssueStatus, IssueType } from '../shared/constants/order-issues';

export interface Issue {
  id: string;
  ticketNumber: string;
  type: IssueType;
  status: IssueStatus;
  resolution?: 'exchange' | 'refund';
  orderId: mongoose.Types.ObjectId;
  orderItemIndex?: number;
  orderItem?: {
    id: string;
    name: string;
    imagePath: string;
    variantDetails?: Record<string, string>;
  };
  notes?: string;
  attachmentFileIds?: string[];
  adminNote?: string;
  createdAt: Date;
  updatedAt: Date;
}

const issueSchema = new mongoose.Schema<Issue>(
  {
    ticketNumber: { type: String, required: true, unique: true },

    orderId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Order',
      required: true,
    },

    type: {
      type: String,
      enum: ['missing_item', 'wrong_item', 'damaged_item', 'late_order'],
      required: true,
    },

    status: {
      type: String,
      enum: ['submitted', 'under_review', 'resolved', 'rejected'],
      default: 'submitted',
    },

    resolution: {
      type: String,
      enum: ['exchange', 'refund'], // ✅ FIX #4
    },

    orderItemIndex: { type: Number },

    orderItem: {
      name: { type: String },
      imagePath: { type: String },
      variantDetails: { type: Map, of: String }, // ✅ FIX #3
    },

    notes: { type: String },

    attachmentFileIds: [{ type: String }], // ✅ FIX #1

    adminNote: { type: String },
  },
  { timestamps: true }
);

issueSchema.index({ orderId: 1, createdAt: -1 });

issueSchema.index(
  { orderId: 1, type: 1 },
  {
    unique: true,
    partialFilterExpression: {
      status: { $in: ['submitted', 'under_review'] },
    },
  }
);

export const IssueModel = mongoose.model<Issue>('Issue', issueSchema);
