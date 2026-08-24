import mongoose, { Schema } from 'mongoose';

export interface IFile {
  originalname: string;
  mimetype: string;
  size: number;
  path: string;
  url: string;
  owner?: mongoose.Types.ObjectId;
  createdAt: Date;
}

const fileSchema = new Schema<IFile>({
  originalname: { type: String, required: true },
  mimetype: { type: String, required: true },
  size: { type: Number, required: true },
  path: { type: String, required: true },
  url: { type: String, required: true },
  owner: { type: Schema.Types.ObjectId, ref: 'User' },
  createdAt: { type: Date, default: Date.now },
});

export const FileModel = mongoose.model<IFile>('File', fileSchema);
