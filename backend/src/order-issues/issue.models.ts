import { IssueStatus, IssueType } from '../shared/constants/order-issues';

export type CreateMissingItemRequest = {
  orderItemIndex: number;
  notes?: string;
  fileIds?: string[];
};

export type CreateWrongItemRequest = {
  orderItemIndex: number;
  resolution: 'exchange' | 'refund';
  fileIds: string[];
  notes?: string;
};

export type CreateDamagedItemRequest = {
  orderItemIndex: number;
  fileIds: string[];
  notes?: string;
};

export type CreateLateOrderRequest = {
  notes?: string;
};

export type IssueResponse = {
  id: string;
  type: IssueType;
  orderItemIndex?: number;
  notes?: string;
  fileIds: string[];
  createdAt: Date;
};

export type CancellationReason =
  | 'changed_mind'
  | 'found_better_price'
  | 'ordered_by_mistake'
  | 'delivery_too_long'
  | 'other';

export type RequestOrderCancellationRequest = {
  reason: CancellationReason;
  comments?: string;
};

export type IssueBreifResponse = {
  id: string;
  ticketNumber: string;
  type: IssueType;
  status: IssueStatus;
  createdAt: Date;
};

export type IssueDetailedResponse = IssueBreifResponse & {
  resolution?: 'exchange' | 'refund';
  orderItem?: {
    name: string;
    imagePath: string;
    variantDetails?: Record<string, string>;
  };
  orderCreatedAt: Date;
  priceAtPurchase?: number;
  notes?: string;
  attachmentUrls?: string[];
  adminNote?: string;
  updatedAt?: Date;
};

export type IssueListResponse = {
  issues: IssueBreifResponse[];
  pagination: {
    currentPage: number;
    totalPages: number;
    totalItems: number;
    limit: number;
  };
};
