import {
  CouponAppliesToValue,
  CouponDiscountTypeValue,
} from '@/entities/coupon.entity';

export type CreateCouponRequest = {
  code?: string;
  name: string;
  description?: string;
  discountType: CouponDiscountTypeValue;
  value?: number;
  maxDiscountCap?: number | null;
  totalUses?: number | null;
  usesPerCustomer?: number;
  minOrder?: number | null;
  firstOrderOnly?: boolean;
  startsAt?: string | null;
  expiresAt?: string | null;
  appliesTo?: CouponAppliesToValue;
  productIds?: string[];
  categoryIds?: string[];
  isActive?: boolean;
};

export type UpdateCouponRequest = Partial<CreateCouponRequest>;

export type CouponResponse = {
  id: string;
  code: string;
  name: string;
  description?: string | null;
  discountType: CouponDiscountTypeValue;
  value: number;
  maxDiscountCap?: number | null;
  totalUses?: number | null;
  usesPerCustomer: number;
  minOrder?: number | null;
  firstOrderOnly: boolean;
  startsAt?: string | null;
  expiresAt?: string | null;
  appliesTo: CouponAppliesToValue;
  productIds: string[];
  categoryIds: string[];
  isActive: boolean;
  usedCount: number;
  createdAt: string;
  updatedAt: string;
};

export type ValidateCouponRequest = {
  code: string;
  cartTotal: number;
  productIds?: string[];
  cartLines?: CouponCartLine[];
};

export type CouponCartLine = {
  productId: string;
  categoryId: string;
  brandId?: string;
  unitPrice: number;
  quantity: number;
};

export type ValidateCouponResponse = {
  valid: boolean;
  discountAmount: number;
  freeShipping: boolean;
  reason?: string;
};
