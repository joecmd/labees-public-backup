import { FashionInteractionModel } from '@/entities/fashion-interaction.entity';
import { Types } from 'mongoose';
import { FashionInteractionRequest } from './fashion-interaction.validations';

const RETENTION_DAYS = 400;
const ENGAGEMENT_WEIGHTS: Record<
  FashionInteractionRequest['eventType'],
  number
> = {
  impression: 0.25,
  product_view: 1,
  image_swipe: 0.5,
  search: 0.75,
  category_view: 0.75,
  brand_view: 0.75,
  color_select: 1.25,
  size_select: 1.25,
  favorite: 2,
  unfavorite: -1,
  add_to_cart: 2,
  remove_from_cart: -1,
  checkout_started: 2.5,
  purchase: 3,
};

class FashionInteractionService {
  async record(userId: string, events: FashionInteractionRequest[]) {
    const expiresAt = new Date(Date.now() + RETENTION_DAYS * 86400000);
    const documents = events.map(event => ({
      user: new Types.ObjectId(userId),
      eventType: event.eventType,
      engagementWeight: ENGAGEMENT_WEIGHTS[event.eventType],
      product: event.productId
        ? new Types.ObjectId(event.productId)
        : undefined,
      brand: event.brandId ? new Types.ObjectId(event.brandId) : undefined,
      category: event.categoryId
        ? new Types.ObjectId(event.categoryId)
        : undefined,
      order: event.orderId ? new Types.ObjectId(event.orderId) : undefined,
      tags: [...new Set(event.tags || [])].map(tag => tag.toLowerCase()),
      selectedColor: event.selectedColor,
      selectedSize: event.selectedSize,
      query: event.query,
      sourceSurface: event.sourceSurface,
      locale: event.locale,
      sessionId: event.sessionId,
      resultPosition: event.resultPosition,
      dwellTimeMs: event.dwellTimeMs,
      occurredAt: event.occurredAt ? new Date(event.occurredAt) : new Date(),
      expiresAt,
    }));

    await FashionInteractionModel.insertMany(documents, { ordered: false });
    return { accepted: documents.length };
  }
}

export const fashionInteractionService = new FashionInteractionService();
