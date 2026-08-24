export type CreateBannerRequest = {
  imageUrl: string;
  surface?: 'mobile' | 'storefront';
  mediaType?: 'image' | 'video';
  placement?: string;
  title?: string;
  subtitle?: string;
  buttonLabel?: string;
  linkUrl?: string;
  entityType?: 'product' | 'brand' | 'category' | null;
  entityId?: string | null;
  isActive?: boolean;
  order?: number;
};

export type UpdateBannerRequest = Partial<CreateBannerRequest>;

export type BannerResponse = {
  id: string;
  imageUrl: string;
  surface: 'mobile' | 'storefront';
  mediaType: 'image' | 'video';
  placement: string;
  title?: string;
  subtitle?: string;
  buttonLabel?: string;
  linkUrl?: string;
  action?: {
    type: 'product' | 'brand' | 'category';
    entityId: string;
  };
  isActive: boolean;
  order: number;
};

export type BannerAdminResponse = {
  id: string;
  imageUrl: string;
  surface: 'mobile' | 'storefront';
  mediaType: 'image' | 'video';
  placement: string;
  title?: string;
  subtitle?: string;
  buttonLabel?: string;
  linkUrl?: string;
  entityType?: 'product' | 'brand' | 'category';
  entityId?: string;
  isActive: boolean;
  order: number;
  createdAt: string;
  updatedAt: string;
};

export type BannerListResponse = {
  banners: BannerResponse[];
};

export type BannerAdminListResponse = {
  banners: BannerAdminResponse[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
};

export type BannerParamsRequest = {
  bannerId: string;
};
