import mongoose from 'mongoose';

export type Label = {
  id: string;
  name: string;
  brand: mongoose.Types.ObjectId; // owning vendor's brand
  createdAt: Date;
  updatedAt: Date;
};

const labelSchema = new mongoose.Schema<Label>(
  {
    name: { type: String, required: true, trim: true },
    brand: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Brand',
      required: true,
      index: true,
    },
  },
  { timestamps: true }
);

// A brand cannot have two labels with the same (case-insensitive) name.
labelSchema.index(
  { brand: 1, name: 1 },
  { unique: true, collation: { locale: 'en', strength: 2 } }
);

export const LabelModel = mongoose.model<Label>('Label', labelSchema);
