export type UserSocialPaginationQuery = {
  page?: number;
  limit?: number;
};

export type ProductIdParams = {
  productId: string;
};

export type BrandIdParams = {
  brandId: string;
};

export type FavoriteProductResponse = {
  id: string;
  name: string;
  originalPrice: number;
  discount?: number;
  discountType?: string;
  currency: string;
  imagePaths: string[];
  brand: {
    id: string;
    name: string;
    logoUrl?: string;
  };
};

export type FollowedBrandResponse = {
  id: string;
  name: string;
  logoUrl?: string;
  coverImageUrl?: string;
  isFollowing: boolean;
};

export type PaginatedResponse = {
  currentPage: number;
  totalPages: number;
  totalItems: number;
  limit: number;
};

export type FavoriteProductsListResponse = {
  products: FavoriteProductResponse[];
  pagination: PaginatedResponse;
};

export type FollowedBrandsListResponse = {
  brands: FollowedBrandResponse[];
  pagination: PaginatedResponse;
};
