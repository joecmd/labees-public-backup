import { BrandModel } from '@/entities/brand.entity';
import { Label, LabelModel } from '@/entities/label.entity';
import { ProductModel } from '@/entities/product.entity';
import ApiError from '@/shared/errors/api-error';
import { Types } from 'mongoose';
import {
  CreateLabelRequest,
  LabelResponse,
  UpdateLabelRequest,
} from './label.models';

class LabelService {
  /** Resolve the brand a vendor owns or is a member of. */
  private async requireVendorBrand(userId: string): Promise<Types.ObjectId> {
    const uid = new Types.ObjectId(userId);
    const brand = await BrandModel.findOne({
      $or: [{ owner: uid }, { members: uid }],
    })
      .select({ _id: 1 })
      .lean<{ _id: Types.ObjectId } | null>();
    if (!brand) throw new ApiError('No brand found for this vendor', 404);
    return brand._id;
  }

  private toResponse(l: Record<string, unknown>): LabelResponse {
    return {
      id: String(l._id),
      name: l.name as string,
      createdAt: (l.createdAt as Date).toISOString(),
      updatedAt: (l.updatedAt as Date).toISOString(),
    };
  }

  async listMine(userId: string): Promise<LabelResponse[]> {
    const brandId = await this.requireVendorBrand(userId);
    const labels = await LabelModel.find({ brand: brandId })
      .sort({ createdAt: -1 })
      .lean();
    return labels.map(l => this.toResponse(l));
  }

  async create(
    userId: string,
    data: CreateLabelRequest
  ): Promise<LabelResponse> {
    const brandId = await this.requireVendorBrand(userId);
    const name = data.name.trim();

    const existing = await LabelModel.findOne({ brand: brandId, name })
      .collation({ locale: 'en', strength: 2 })
      .lean<Label | null>();
    if (existing) throw new ApiError('A label with this name already exists', 409);

    const label = await LabelModel.create({ name, brand: brandId });
    return this.toResponse(label.toObject());
  }

  async update(
    userId: string,
    labelId: string,
    data: UpdateLabelRequest
  ): Promise<LabelResponse> {
    const brandId = await this.requireVendorBrand(userId);
    const existing = await LabelModel.findOne({
      _id: labelId,
      brand: brandId,
    }).lean<Label | null>();
    if (!existing) throw new ApiError('Label not found', 404);

    const update: Record<string, unknown> = {};
    if (data.name !== undefined) {
      const name = data.name.trim();
      const clash = await LabelModel.findOne({
        _id: { $ne: labelId },
        brand: brandId,
        name,
      })
        .collation({ locale: 'en', strength: 2 })
        .lean<Label | null>();
      if (clash) throw new ApiError('A label with this name already exists', 409);
      update.name = name;
    }

    // Scope the update to THIS vendor's brand so a vendor can't edit another's.
    const label = await LabelModel.findOneAndUpdate(
      { _id: labelId, brand: brandId },
      update,
      { new: true }
    ).lean();
    if (!label) throw new ApiError('Label not found', 404);
    return this.toResponse(label);
  }

  async delete(userId: string, labelId: string): Promise<void> {
    const brandId = await this.requireVendorBrand(userId);
    const res = await LabelModel.findOneAndDelete({
      _id: labelId,
      brand: brandId,
    });
    if (!res) throw new ApiError('Label not found', 404);

    // Remove the deleted label from any products that referenced it.
    await ProductModel.updateMany(
      { brand: brandId, labels: res._id },
      { $pull: { labels: res._id } }
    );
  }
}

export const labelService = new LabelService();
