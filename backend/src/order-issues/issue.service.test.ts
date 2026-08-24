import { Types } from 'mongoose';
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { FileModel } from '../entities/file.entity';
import { BrandModel } from '../entities/brand.entity';
import { IssueModel } from '../entities/issue.entity';
import { OrderModel } from '../entities/order.entity';
import { OrderStatus } from '../shared/constants/orders';
import { issueService } from './issue.service';

const originalOrderFindOne = OrderModel.findOne;
const originalOrderFindById = OrderModel.findById;
const originalOrderFindOneAndUpdate = OrderModel.findOneAndUpdate;
const originalIssueFindOne = IssueModel.findOne;
const originalIssueFind = IssueModel.find;
const originalIssueCountDocuments = IssueModel.countDocuments;
const originalIssueSave = IssueModel.prototype.save;
const originalFileFind = FileModel.find;
const originalBrandFindOne = BrandModel.findOne;

function restoreAllMocks() {
  (OrderModel as { findOne: typeof OrderModel.findOne }).findOne =
    originalOrderFindOne;
  (OrderModel as { findById: typeof OrderModel.findById }).findById =
    originalOrderFindById;
  (
    OrderModel as { findOneAndUpdate: typeof OrderModel.findOneAndUpdate }
  ).findOneAndUpdate = originalOrderFindOneAndUpdate;
  (IssueModel as { findOne: typeof IssueModel.findOne }).findOne =
    originalIssueFindOne;
  (IssueModel as { find: typeof IssueModel.find }).find = originalIssueFind;
  (
    IssueModel as { countDocuments: typeof IssueModel.countDocuments }
  ).countDocuments = originalIssueCountDocuments;
  (IssueModel.prototype as { save: typeof IssueModel.prototype.save }).save =
    originalIssueSave;
  (FileModel as { find: typeof FileModel.find }).find = originalFileFind;
  (BrandModel as { findOne: typeof BrandModel.findOne }).findOne =
    originalBrandFindOne;
}

function withRestoredMocks(fn: () => Promise<void>) {
  return async () => {
    try {
      await fn();
    } finally {
      restoreAllMocks();
    }
  };
}

function makeQueryResult<T>(value: T) {
  return {
    select: async () => value,
  };
}

function makeOrder(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    customer: new Types.ObjectId(),
    status: OrderStatus.PENDING,
    items: [
      {
        priceAtPurchase: 145.5,
        productSnapshot: {
          name: 'Mock Product',
          imagePath: 'https://cdn.example.com/p.jpg',
          variantDetails: {
            size: 'M',
            color: 'Black',
          },
        },
      },
    ],
    estimatedDeliveryDate: new Date(Date.now() - 24 * 60 * 60 * 1000),
    createdAt: new Date('2026-02-15T09:00:00.000Z'),
    ...overrides,
  };
}

function makeIssue(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    id: new Types.ObjectId().toString(),
    ticketNumber: 'TKT-260401-ABC123',
    type: 'missing_item',
    status: 'submitted',
    orderItem: {
      name: 'Mock Product',
      imagePath: 'https://cdn.example.com/p.jpg',
      variantDetails: {
        size: 'M',
        color: 'Black',
      },
    },
    notes: 'Missing from package',
    attachmentFileIds: [],
    createdAt: new Date('2026-03-01T10:00:00.000Z'),
    updatedAt: new Date('2026-03-01T10:00:00.000Z'),
    ...overrides,
  };
}

test(
  'createMissingItemIssue returns 409 with existing issue details',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const order = makeOrder();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        lean: async () => order,
      });

    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne = (
      query: unknown
    ) => {
      const parsedQuery = query as Record<string, unknown>;

      if (parsedQuery.status) {
        return makeQueryResult({
          _id: new Types.ObjectId('64f1a2b3c4d5e6f7a8b9c0d1'),
          ticketNumber: 'TKT-260301-AB12CD',
        });
      }

      return makeQueryResult(null);
    };

    const result = await issueService.createMissingItemIssue(
      customerId,
      order._id.toString(),
      {
        orderItemIndex: 0,
      }
    );

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 409);
    assert.equal(
      result.error,
      'An active missing_item report already exists for this order.'
    );
    assert.deepEqual(result.details, {
      existingIssueId: '64f1a2b3c4d5e6f7a8b9c0d1',
      existingTicketNumber: 'TKT-260301-AB12CD',
    });
  })
);

test(
  'createDamagedItemIssue validates file ownership and returns 422',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const order = makeOrder();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        lean: async () => order,
      });

    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne = () =>
      makeQueryResult(null);

    (FileModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeQueryResult([]);

    const result = await issueService.createDamagedItemIssue(
      customerId,
      order._id.toString(),
      {
        orderItemIndex: 0,
        fileIds: [new Types.ObjectId().toString()],
      }
    );

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 422);
    assert.equal(
      result.error,
      'One or more file IDs are invalid or do not belong to you.'
    );
  })
);

test(
  'createLateOrderIssue allows submission without estimatedDeliveryDate',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const order = makeOrder({ estimatedDeliveryDate: undefined });

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        lean: async () => order,
      });

    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne = () =>
      makeQueryResult(null);

    (IssueModel.prototype as { save: () => Promise<unknown> }).save =
      async function saveMock(this: Record<string, unknown>) {
        return {
          ...makeIssue({
            id: new Types.ObjectId().toString(),
            type: this.type,
            status: this.status,
            orderItemIndex: this.orderItemIndex,
            orderItem: this.orderItem,
            attachmentFileIds: this.attachmentFileIds,
            notes: this.notes,
          }),
        };
      };

    const result = await issueService.createLateOrderIssue(
      customerId,
      order._id.toString(),
      { notes: 'Still waiting' }
    );

    assert.equal(result.isSuccess, true);
    const value = result.getValue();
    assert.equal(value.type, 'late_order');
  })
);

test(
  'createWrongItemIssue stores issue using orderItemIndex and returns success payload',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const order = makeOrder();
    const fileId = new Types.ObjectId().toString();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        lean: async () => order,
      });

    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne = () =>
      makeQueryResult(null);

    (FileModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeQueryResult([{ _id: new Types.ObjectId(fileId) }]);

    (IssueModel.prototype as { save: () => Promise<unknown> }).save =
      async function saveMock(this: Record<string, unknown>) {
        return {
          ...makeIssue({
            id: new Types.ObjectId().toString(),
            type: this.type,
            status: this.status,
            orderItemIndex: this.orderItemIndex,
            orderItem: this.orderItem,
            attachmentFileIds: this.attachmentFileIds,
          }),
        };
      };

    const result = await issueService.createWrongItemIssue(
      customerId,
      order._id.toString(),
      {
        orderItemIndex: 0,
        resolution: 'exchange',
        fileIds: [fileId],
        notes: 'Wrong color sent',
      }
    );

    assert.equal(result.isSuccess, true);
    const value = result.getValue();
    assert.equal(value.type, 'wrong_item');
    assert.equal(value.orderItemIndex, 0);
    assert.deepEqual(value.fileIds, [fileId]);
  })
);

test(
  'getIssue enforces order ownership and maps attachment URLs',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const order = makeOrder();
    const issueId = new Types.ObjectId().toString();
    const fileId = new Types.ObjectId().toString();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        lean: async () => order,
      });

    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () =>
        makeIssue({
          _id: new Types.ObjectId(issueId),
          attachmentFileIds: [fileId],
        });

    (FileModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeQueryResult([
        {
          _id: new Types.ObjectId(fileId),
          url: 'https://cdn.labees.com/uploads/issues/a.jpg',
        },
      ]);

    const result = await issueService.getIssue(
      customerId,
      order._id.toString(),
      issueId
    );

    assert.equal(result.isSuccess, true);
    const payload = result.getValue();
    assert.deepEqual(payload.attachmentUrls, [
      'https://cdn.labees.com/uploads/issues/a.jpg',
    ]);
    assert.equal(
      payload.orderCreatedAt.toISOString(),
      '2026-02-15T09:00:00.000Z'
    );
  })
);

test(
  'getIssue returns immutable order snapshot price and resolution',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const order = makeOrder();
    const issueId = new Types.ObjectId().toString();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({ lean: async () => order });
    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () =>
        makeIssue({
          _id: new Types.ObjectId(issueId),
          orderItemIndex: 0,
          resolution: 'exchange',
        });

    const result = await issueService.getIssue(
      customerId,
      order._id.toString(),
      issueId
    );

    assert.equal(result.isSuccess, true);
    assert.equal(result.getValue().priceAtPurchase, 145.5);
    assert.equal(result.getValue().resolution, 'exchange');
  })
);

test(
  'brand owner cannot access an issue from another brand order',
  withRestoredMocks(async () => {
    const vendorId = new Types.ObjectId().toString();
    const orderId = new Types.ObjectId().toString();
    const issueId = new Types.ObjectId().toString();

    (BrandModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        select: () => ({
          lean: async () => ({ _id: new Types.ObjectId() }),
        }),
      });
    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({ lean: async () => null });

    const result = await issueService.getIssue(
      vendorId,
      orderId,
      issueId,
      'brand_owner'
    );

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 404);
    assert.equal(result.error, 'Order not found');
  })
);

test(
  'updateIssueStatus accepts a valid transition and saves its internal note',
  withRestoredMocks(async () => {
    const adminId = new Types.ObjectId().toString();
    const order = makeOrder();
    const issue = makeIssue({
      orderId: order._id,
      orderItemIndex: 0,
      save: async () => undefined,
    });

    (OrderModel as { findById: (...args: unknown[]) => unknown }).findById =
      () => ({ lean: async () => order });
    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () => issue;

    const result = await issueService.updateIssueStatus(
      adminId,
      'admin',
      order._id.toString(),
      issue._id.toString(),
      'under_review',
      'Reviewing the customer evidence.'
    );

    assert.equal(result.isSuccess, true);
    assert.equal(issue.status, 'under_review');
    assert.equal(
      (issue as Record<string, unknown>).adminNote,
      'Reviewing the customer evidence.'
    );
  })
);

test(
  'updateIssueStatus rejects terminal decisions without an internal note',
  withRestoredMocks(async () => {
    const adminId = new Types.ObjectId().toString();
    const order = makeOrder();
    const issue = makeIssue({
      status: 'under_review',
      save: async () => undefined,
    });

    (OrderModel as { findById: (...args: unknown[]) => unknown }).findById =
      () => ({ lean: async () => order });
    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () => issue;

    const result = await issueService.updateIssueStatus(
      adminId,
      'admin',
      order._id.toString(),
      issue._id.toString(),
      'resolved'
    );

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 422);
    assert.equal(issue.status, 'under_review');
  })
);

test(
  'updateIssueStatus rejects backward and skipped transitions',
  withRestoredMocks(async () => {
    const adminId = new Types.ObjectId().toString();
    const order = makeOrder();
    const issue = makeIssue({ save: async () => undefined });

    (OrderModel as { findById: (...args: unknown[]) => unknown }).findById =
      () => ({ lean: async () => order });
    (IssueModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () => issue;

    const result = await issueService.updateIssueStatus(
      adminId,
      'admin',
      order._id.toString(),
      issue._id.toString(),
      'resolved',
      'Attempted to skip review.'
    );

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 400);
    assert.match(result.error ?? '', /Invalid status transition/);
    assert.equal(issue.status, 'submitted');
  })
);

test(
  'requestOrderCancellation updates status to cancellation_requested',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const orderId = new Types.ObjectId().toString();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        lean: async () =>
          makeOrder({
            _id: new Types.ObjectId(orderId),
          }),
      });

    (
      OrderModel as { findOneAndUpdate: (...args: unknown[]) => unknown }
    ).findOneAndUpdate = async () => ({
      _id: new Types.ObjectId(orderId),
      status: OrderStatus.CANCELLATION_REQUESTED,
    });

    const result = await issueService.requestOrderCancellation(
      customerId,
      orderId,
      'changed_mind'
    );

    assert.equal(result.isSuccess, true);
    assert.deepEqual(result.getValue(), {
      order: {
        id: orderId,
        status: OrderStatus.CANCELLATION_REQUESTED,
        message:
          'Your cancellation request has been submitted and is under review.',
      },
    });
  })
);

test(
  'requestOrderCancellation returns 422 when order is not cancellable',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const orderId = new Types.ObjectId().toString();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        lean: async () => makeOrder({ _id: new Types.ObjectId(orderId) }),
      });

    (
      OrderModel as { findOneAndUpdate: (...args: unknown[]) => unknown }
    ).findOneAndUpdate = async () => null;

    const result = await issueService.requestOrderCancellation(
      customerId,
      orderId,
      'delivery_too_long'
    );

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 422);
    assert.equal(
      result.error,
      'This order cannot be cancelled because it has already been shipped.'
    );
  })
);

test(
  'getOrderIssues returns paginated response for owned order',
  withRestoredMocks(async () => {
    const customerId = new Types.ObjectId().toString();
    const order = makeOrder();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => ({
        lean: async () => order,
      });

    (IssueModel as { find: (...args: unknown[]) => unknown }).find = () => ({
      sort: () => ({
        skip: () => ({
          limit: async () => [makeIssue()],
        }),
      }),
    });

    (
      IssueModel as { countDocuments: (...args: unknown[]) => unknown }
    ).countDocuments = async () => 1;

    const result = await issueService.getOrderIssues(
      customerId,
      order._id.toString(),
      1,
      20
    );

    assert.equal(result.isSuccess, true);
    const payload = result.getValue();
    assert.equal(payload.issues.length, 1);
    assert.deepEqual(payload.pagination, {
      currentPage: 1,
      totalPages: 1,
      totalItems: 1,
      limit: 20,
    });
  })
);
