export type ProductReviewPaginationQuery = {
  page?: number;
  limit?: number;
};

export type AddProductReviewRequest = {
  rating: number;
  title: string;
  comment: string;
};

export type UpdateProductReviewRequest = {
  rating?: number;
  title?: string;
  comment?: string;
};

export type ProductIdParams = {
  productId: string;
};

export type ProductReviewParams = {
  productId: string;
  reviewId: string;
};

export type ProductReviewResponse = {
  id: string;
  user: {
    id: string;
    fullName: string;
  };
  rating: number;
  title: string;
  comment: string;
  product?: {
    id: string;
    name: string;
    imageUrl?: string;
  };
  createdAt: Date;
  updatedAt: Date;
};

export type ProductReviewsSummary = {
  averageRating: number;
  totalReviews: number;
  ratingDistribution: Record<1 | 2 | 3 | 4 | 5, number>;
};

export type ProductReviewsPagination = {
  currentPage: number;
  totalPages: number;
  totalItems: number;
  limit: number;
};

export type ProductReviewsListResponse = {
  summary: ProductReviewsSummary;
  reviews: ProductReviewResponse[];
  pagination: ProductReviewsPagination;
};
