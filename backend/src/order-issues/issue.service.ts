import crypto from 'crypto';
import { BrandModel } from '../entities/brand.entity';
import { FileModel } from '../entities/file.entity';
import { Issue, IssueModel } from '../entities/issue.entity';
import { OrderModel } from '../entities/order.entity';
import {
  ACTIVE_ISSUE_STATUSES,
  CANCELLABLE_STATUSES,
  IssueType,
  TICKET,
} from '../shared/constants/order-issues';
import { OrderStatus } from '../shared/constants/orders';
import { UserRoles } from '../shared/constants/user';
import { Result } from '../shared/kernal/result.type';
import { OrderIssueMapper } from './issue.mapper';
import {
  CancellationReason,
  CreateDamagedItemRequest,
  CreateLateOrderRequest,
  CreateMissingItemRequest,
  CreateWrongItemRequest,
  IssueDetailedResponse,
  IssueListResponse,
  IssueResponse,
} from './issue.models';

interface OrderItem {
  priceAtPurchase: number;
  productSnapshot: {
    name: string;
    imagePath: string;
    variantDetails?: {
      size?: string;
      color?: string;
      colorHex?: string;
    };
  };
}

interface OrderDocument {
  _id: { toString(): string };
  status: string;
  items: OrderItem[];
  estimatedDeliveryDate?: Date;
  createdAt: Date;
}

type OrderItemSnapshot = Pick<
  OrderItem['productSnapshot'],
  'name' | 'imagePath' | 'variantDetails'
>;

type DuplicateIssueDetails = {
  existingIssueId: string;
  existingTicketNumber: string;
};

export class IssueService {
  private extractErrorMessage(error: unknown): string {
    return error instanceof Error ? error.message : 'Unknown error';
  }

  private formatTicketDate(date: Date): string {
    return date.toISOString().slice(2, 10).replace(/-/g, '');
  }

  private generateTicketNumber(): string {
    const random = crypto.randomBytes(3).toString('hex').toUpperCase();
    const date = this.formatTicketDate(new Date());
    return `${TICKET}-${date}-${random}`;
  }

  private async getCustomerOrder(
    customerId: string,
    orderId: string
  ): Promise<OrderDocument | null> {
    return OrderModel.findOne({
      _id: orderId,
      customer: customerId,
    }).lean<OrderDocument>();
  }

  private async getOrderForRole(
    userId: string,
    role: string,
    orderId: string
  ): Promise<OrderDocument | null> {
    if (role === UserRoles.ADMIN || role === UserRoles.SUPER_ADMIN) {
      return OrderModel.findById(orderId).lean<OrderDocument>();
    }

    if (role === UserRoles.BRAND_OWNER) {
      // Find the brand owned by this user
      const brand = await BrandModel.findOne({ owner: userId })
        .select({ _id: 1 })
        .lean<{ _id: import('mongoose').Types.ObjectId }>();
      if (!brand) return null;
      return OrderModel.findOne({
        _id: orderId,
        brand: brand._id,
      }).lean<OrderDocument>();
    }

    // Customer
    return this.getCustomerOrder(userId, orderId);
  }

  private async getDuplicateActiveIssue(
    orderId: unknown,
    type: string
  ): Promise<DuplicateIssueDetails | null> {
    const existing = await IssueModel.findOne({
      orderId,
      type,
      status: { $in: ACTIVE_ISSUE_STATUSES },
    }).select({ _id: 1, ticketNumber: 1 });
    if (!existing) return null;

    return {
      existingIssueId: existing._id.toString(),
      existingTicketNumber: existing.ticketNumber,
    };
  }

  private async mapFileIdsToUrls(fileIds?: string[]): Promise<string[]> {
    if (!fileIds || fileIds.length === 0) return [];

    const files = await FileModel.find({
      _id: { $in: fileIds },
    }).select({ _id: 1, url: 1 });

    const urlById = new Map(files.map(file => [file._id.toString(), file.url]));

    return fileIds
      .map(fileId => urlById.get(fileId))
      .filter((url): url is string => !!url);
  }

  private getIssueOrderContext(order: OrderDocument, issue: Issue) {
    const item =
      issue.orderItemIndex === undefined
        ? undefined
        : order.items[issue.orderItemIndex];

    return {
      createdAt: order.createdAt,
      priceAtPurchase: item?.priceAtPurchase,
    };
  }

  private async validateFileOwnership(
    customerId: string,
    fileIds?: string[]
  ): Promise<Result<never> | null> {
    if (!fileIds || fileIds.length === 0) return null;

    const uniqueFileIds = [...new Set(fileIds)];
    const files = await FileModel.find({
      _id: { $in: uniqueFileIds },
      owner: customerId,
    }).select({ _id: 1 });

    if (files.length !== uniqueFileIds.length) {
      return Result.fail(
        'One or more file IDs are invalid or do not belong to you.',
        422
      );
    }

    return null;
  }

  private async validateIssueCreation(
    order: OrderDocument,
    type: IssueType
  ): Promise<Result<never> | null> {
    if (type !== 'late_order') {
      const duplicateIssue = await this.getDuplicateActiveIssue(
        order._id,
        type
      );
      if (duplicateIssue) {
        return Result.fail(
          `An active ${type} report already exists for this order.`,
          409,
          duplicateIssue
        );
      }
    }

    return null;
  }

  private resolveOrderItem(
    order: OrderDocument,
    orderItemIndex?: number
  ): Result<OrderItemSnapshot | undefined> {
    if (orderItemIndex === undefined) return Result.ok(undefined);

    if (orderItemIndex < 0 || orderItemIndex >= order.items.length) {
      return Result.fail('orderItemIndex is out of range for this order.', 422);
    }

    const item = order.items[orderItemIndex];
    if (!item) return Result.fail('Order item not found.', 422);

    const { name, imagePath, variantDetails } = item.productSnapshot;
    return Result.ok({
      name,
      imagePath,
      variantDetails,
    });
  }

  async getOrderIssues(
    userId: string,
    orderId: string,
    page = 1,
    limit = 20,
    role: string = UserRoles.CUSTOMER
  ): Promise<Result<IssueListResponse>> {
    try {
      const order = await this.getOrderForRole(userId, role, orderId);
      if (!order) return Result.fail('Order not found', 404);

      const skip = (page - 1) * limit;

      const [issues, totalItems] = await Promise.all([
        IssueModel.find({ orderId })
          .sort({ createdAt: -1 })
          .skip(skip)
          .limit(limit),
        IssueModel.countDocuments({ orderId }),
      ]);

      return Result.ok({
        issues: issues.map(OrderIssueMapper.toBriefResponse),
        pagination: {
          currentPage: page,
          totalPages: Math.ceil(totalItems / limit),
          totalItems,
          limit,
        },
      });
    } catch (error) {
      return Result.fail(this.extractErrorMessage(error), 500);
    }
  }

  async getIssue(
    userId: string,
    orderId: string,
    issueId: string,
    role: string = UserRoles.CUSTOMER
  ): Promise<Result<IssueDetailedResponse>> {
    try {
      const order = await this.getOrderForRole(userId, role, orderId);
      if (!order) return Result.fail('Order not found', 404);

      const issue = await IssueModel.findOne({ _id: issueId, orderId });
      if (!issue) return Result.fail('Issue not found', 404);

      const attachmentUrls = await this.mapFileIdsToUrls(
        issue.attachmentFileIds
      );

      return Result.ok(
        OrderIssueMapper.toDetailedResponse(
          issue,
          attachmentUrls,
          this.getIssueOrderContext(order, issue),
          role === UserRoles.ADMIN ||
            role === UserRoles.SUPER_ADMIN ||
            role === UserRoles.BRAND_OWNER
        )
      );
    } catch (error) {
      return Result.fail(this.extractErrorMessage(error), 500);
    }
  }

  private async createIssueOfType(
    customerId: string,
    orderId: string,
    type: IssueType,
    data: {
      orderItemIndex?: number;
      resolution?: 'exchange' | 'refund';
      notes?: string;
      fileIds?: string[];
    }
  ): Promise<Result<IssueResponse>> {
    try {
      const order = await this.getCustomerOrder(customerId, orderId);
      if (!order) return Result.fail('Order not found', 404);

      const validationError = await this.validateIssueCreation(order, type);
      if (validationError) return validationError;

      const fileValidationError = await this.validateFileOwnership(
        customerId,
        data.fileIds
      );
      if (fileValidationError) return fileValidationError;

      const itemResult = this.resolveOrderItem(order, data.orderItemIndex);
      if (!itemResult.isSuccess)
        return Result.fail(
          itemResult.error ?? 'Order item not found',
          itemResult.statusCode
        );

      const savedIssue = await new IssueModel({
        ticketNumber: this.generateTicketNumber(),
        type,
        status: 'submitted',
        resolution: data.resolution,
        orderItemIndex: data.orderItemIndex,
        orderItem:
          data.orderItemIndex !== undefined ? itemResult.getValue() : undefined,
        notes: data.notes,
        attachmentFileIds: data.fileIds ?? [],
        orderId,
      }).save();

      return Result.ok(OrderIssueMapper.toIssueResponse(savedIssue));
    } catch (error) {
      return Result.fail(
        `Failed to create issue: ${this.extractErrorMessage(error)}`,
        500
      );
    }
  }

  async createMissingItemIssue(
    customerId: string,
    orderId: string,
    data: CreateMissingItemRequest
  ): Promise<Result<IssueResponse>> {
    return this.createIssueOfType(customerId, orderId, 'missing_item', {
      orderItemIndex: data.orderItemIndex,
      notes: data.notes,
      fileIds: data.fileIds,
    });
  }

  async createWrongItemIssue(
    customerId: string,
    orderId: string,
    data: CreateWrongItemRequest
  ): Promise<Result<IssueResponse>> {
    return this.createIssueOfType(customerId, orderId, 'wrong_item', {
      orderItemIndex: data.orderItemIndex,
      resolution: data.resolution,
      notes: data.notes,
      fileIds: data.fileIds,
    });
  }

  async createDamagedItemIssue(
    customerId: string,
    orderId: string,
    data: CreateDamagedItemRequest
  ): Promise<Result<IssueResponse>> {
    return this.createIssueOfType(customerId, orderId, 'damaged_item', {
      orderItemIndex: data.orderItemIndex,
      notes: data.notes,
      fileIds: data.fileIds,
    });
  }

  async createLateOrderIssue(
    customerId: string,
    orderId: string,
    data: CreateLateOrderRequest
  ): Promise<Result<IssueResponse>> {
    return this.createIssueOfType(customerId, orderId, 'late_order', {
      notes: data.notes,
    });
  }

  async requestOrderCancellation(
    customerId: string,
    orderId: string,
    reason: CancellationReason,
    comments?: string
  ): Promise<
    Result<{
      order: {
        id: string;
        status: string;
        message: string;
      };
    }>
  > {
    try {
      const order = await this.getCustomerOrder(customerId, orderId);
      if (!order) return Result.fail('Order not found', 404);

      const updatedOrder = await OrderModel.findOneAndUpdate(
        {
          _id: orderId,
          customer: customerId,
          status: { $in: CANCELLABLE_STATUSES },
        },
        {
          $set: {
            status: OrderStatus.CANCELLATION_REQUESTED,
            cancellationReason: reason,
            cancellationComments: comments,
          },
        },
        {
          new: true,
          projection: { _id: 1, status: 1 },
        }
      );

      if (!updatedOrder) {
        return Result.fail(
          'This order cannot be cancelled because it has already been shipped.',
          422
        );
      }

      return Result.ok({
        order: {
          id: updatedOrder._id.toString(),
          status: updatedOrder.status,
          message:
            'Your cancellation request has been submitted and is under review.',
        },
      });
    } catch (error) {
      return Result.fail(
        `Failed to request cancellation: ${this.extractErrorMessage(error)}`,
        500
      );
    }
  }

  async updateIssueStatus(
    userId: string,
    role: string,
    orderId: string,
    issueId: string,
    newStatus: string,
    adminNote?: string
  ): Promise<Result<IssueDetailedResponse>> {
    try {
      // Only admin/super_admin and brand_owner can update issue status
      if (
        role !== UserRoles.ADMIN &&
        role !== UserRoles.SUPER_ADMIN &&
        role !== UserRoles.BRAND_OWNER
      ) {
        return Result.fail('Insufficient permissions', 403);
      }

      const order = await this.getOrderForRole(userId, role, orderId);
      if (!order) return Result.fail('Order not found', 404);

      const issue = await IssueModel.findOne({ _id: issueId, orderId });
      if (!issue) return Result.fail('Issue not found', 404);

      // Validate status transition
      const VALID_STATUS_TRANSITIONS: Record<string, string[]> = {
        submitted: ['under_review', 'rejected'],
        under_review: ['resolved', 'rejected'],
        resolved: [],
        rejected: [],
      };
      const allowedNextStatuses = VALID_STATUS_TRANSITIONS[issue.status] ?? [];
      if (!allowedNextStatuses.includes(newStatus)) {
        return Result.fail(
          `Invalid status transition from '${issue.status}' to '${newStatus}'. Allowed: [${allowedNextStatuses.join(', ')}]`,
          400
        );
      }

      if (
        (newStatus === 'resolved' || newStatus === 'rejected') &&
        !adminNote?.trim()
      ) {
        return Result.fail(
          'An internal decision note is required to resolve or reject an issue.',
          422
        );
      }

      issue.status = newStatus as Issue['status'];
      if (adminNote !== undefined) {
        issue.adminNote = adminNote;
      }
      await issue.save();

      const attachmentUrls = await this.mapFileIdsToUrls(
        issue.attachmentFileIds
      );
      return Result.ok(
        OrderIssueMapper.toDetailedResponse(
          issue,
          attachmentUrls,
          this.getIssueOrderContext(order, issue),
          true
        )
      );
    } catch (error) {
      return Result.fail(
        `Failed to update issue status: ${this.extractErrorMessage(error)}`,
        500
      );
    }
  }
}

export const issueService = new IssueService();
