import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  CustomerIssueModel,
  FileModel,
  OrderModel,
  ProductModel,
  UserModel,
} from '@/entities';
import { IssueStatus, IssueType } from '@/shared/constants/issues';
import { Types } from 'mongoose';
import { helpService } from './help.service';

const originalIssueFind = CustomerIssueModel.find;
const originalIssueCount = CustomerIssueModel.countDocuments;
const originalIssueFindOne = CustomerIssueModel.findOne;
const originalIssueCreate = CustomerIssueModel.create;

const originalFileFind = FileModel.find;
const originalOrderExists = OrderModel.exists;
const originalProductExists = ProductModel.exists;
const originalUserFindById = UserModel.findById;

function restoreAllMocks() {
  (CustomerIssueModel as { find: typeof CustomerIssueModel.find }).find =
    originalIssueFind;
  (
    CustomerIssueModel as {
      countDocuments: typeof CustomerIssueModel.countDocuments;
    }
  ).countDocuments = originalIssueCount;
  (
    CustomerIssueModel as { findOne: typeof CustomerIssueModel.findOne }
  ).findOne = originalIssueFindOne;
  (CustomerIssueModel as { create: typeof CustomerIssueModel.create }).create =
    originalIssueCreate;

  (FileModel as { find: typeof FileModel.find }).find = originalFileFind;
  (OrderModel as { exists: typeof OrderModel.exists }).exists =
    originalOrderExists;
  (ProductModel as { exists: typeof ProductModel.exists }).exists =
    originalProductExists;
  (UserModel as { findById: typeof UserModel.findById }).findById =
    originalUserFindById;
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

function makeSelectResult<T>(value: T) {
  return {
    select: async () => value,
  };
}

function makeUserFindByIdResult<T>(value: T) {
  return {
    select: () => ({
      lean: async () => value,
    }),
  };
}

function makeTicketsFindChain(items: unknown[]) {
  return {
    sort: () => ({
      skip: () => ({
        limit: () => ({
          lean: async () => items,
        }),
      }),
    }),
  };
}

function makeTicketFindOneLeanResult(value: unknown) {
  return {
    lean: async () => value,
  };
}

function makeTicket(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    ticketNumber: 'TKT-260416-AB12CD',
    customer: new Types.ObjectId(),
    type: IssueType.ORDER_RELATED,
    priority: 'medium',
    status: IssueStatus.OPEN,
    subject: 'Need help with my order',
    description: 'The order arrived but one item is missing.',
    customerEmail: 'john@example.com',
    customerPhone: '+20123456789',
    messages: [
      {
        sender: new Types.ObjectId(),
        senderType: 'customer' as const,
        message: 'Initial message',
        timestamp: new Date('2026-04-16T10:00:00.000Z'),
        attachments: [],
      },
    ],
    source: 'mobile' as const,
    tags: ['order'],
    createdAt: new Date('2026-04-16T10:00:00.000Z'),
    updatedAt: new Date('2026-04-16T10:00:00.000Z'),
    ...overrides,
  };
}

test(
  'getContactInfo returns public support details',
  withRestoredMocks(async () => {
    const result = helpService.getContactInfo();

    assert.equal(result.isSuccess, true);
    assert.deepEqual(result.getValue(), {
      email: 'support@labees.com',
      phone: '+201000000000',
      whatsapp: '+201000000000',
      workingHours: 'Sun-Thu 9:00 AM - 6:00 PM',
    });
  })
);

test(
  'listTickets returns paginated help tickets',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (CustomerIssueModel as { find: (...args: unknown[]) => unknown }).find =
      () => makeTicketsFindChain([makeTicket()]);

    (
      CustomerIssueModel as {
        countDocuments: (...args: unknown[]) => unknown;
      }
    ).countDocuments = async () => 1;

    const result = await helpService.listTickets(userId, {
      page: 1,
      limit: 20,
      status: IssueStatus.OPEN,
      type: IssueType.ORDER_RELATED,
    });

    assert.equal(result.isSuccess, true);
    const payload = result.getValue();
    assert.equal(payload.tickets.length, 1);
    assert.equal(payload.tickets[0].ticketNumber, 'TKT-260416-AB12CD');
    assert.deepEqual(payload.pagination, {
      currentPage: 1,
      totalPages: 1,
      totalItems: 1,
      limit: 20,
    });
  })
);

test(
  'getTicket maps message attachment URLs',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const ticketId = new Types.ObjectId().toString();
    const fileId = new Types.ObjectId();

    const ticket = makeTicket({
      _id: new Types.ObjectId(ticketId),
      messages: [
        {
          sender: new Types.ObjectId(),
          senderType: 'customer' as const,
          message: 'Please see image',
          timestamp: new Date('2026-04-16T10:30:00.000Z'),
          attachments: [fileId],
        },
      ],
    });

    (
      CustomerIssueModel as { findOne: (...args: unknown[]) => unknown }
    ).findOne = () => makeTicketFindOneLeanResult(ticket);

    (FileModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeSelectResult([
        {
          _id: fileId,
          url: 'https://cdn.labees.com/help/attachment.jpg',
        },
      ]);

    const result = await helpService.getTicket(userId, ticketId);

    assert.equal(result.isSuccess, true);
    const payload = result.getValue();
    assert.equal(payload.messages.length, 1);
    assert.deepEqual(payload.messages[0].attachmentUrls, [
      'https://cdn.labees.com/help/attachment.jpg',
    ]);
  })
);

test(
  'createTicket creates customer help ticket successfully',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const orderId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    const fileId = new Types.ObjectId().toString();
    let createdPayload: {
      source?: string;
      tags?: string[];
    } | null = null;

    (UserModel as { findById: (...args: unknown[]) => unknown }).findById =
      () =>
        makeUserFindByIdResult({
          _id: new Types.ObjectId(userId),
          email: 'john@example.com',
          phoneNumber: '+20123456789',
        });

    (OrderModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: orderId });
    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (FileModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeSelectResult([{ _id: new Types.ObjectId(fileId) }]);

    (CustomerIssueModel as { create: (...args: unknown[]) => unknown }).create =
      async (payload: unknown) => {
        createdPayload = payload as {
          source?: string;
          tags?: string[];
        };
        return {
          _id: new Types.ObjectId(),
          ticketNumber: 'TKT-260416-ZZ11YY',
        };
      };

    const result = await helpService.createTicket(userId, {
      type: IssueType.ORDER_RELATED,
      subject: 'Issue with delivered order',
      description: 'One product arrived in damaged condition',
      relatedOrderId: orderId,
      relatedProductId: productId,
      attachmentFileIds: [fileId],
      tags: ['Damage', 'Delivery'],
    });

    assert.equal(result.isSuccess, true);
    const payload = result.getValue();
    assert.equal(payload.ticket.ticketNumber, 'TKT-260416-ZZ11YY');
    assert.equal(
      (createdPayload as { source?: string; tags?: string[] } | null)?.source,
      'mobile'
    );
    assert.deepEqual(
      (createdPayload as { source?: string; tags?: string[] } | null)?.tags,
      ['damage', 'delivery']
    );
  })
);

test(
  'createTicket fails when related order does not belong to customer',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const orderId = new Types.ObjectId().toString();

    (UserModel as { findById: (...args: unknown[]) => unknown }).findById =
      () =>
        makeUserFindByIdResult({
          _id: new Types.ObjectId(userId),
          email: 'john@example.com',
        });

    (OrderModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => null;

    const result = await helpService.createTicket(userId, {
      type: IssueType.ORDER_RELATED,
      subject: 'Order inquiry',
      description: 'I need support regarding my order timeline',
      relatedOrderId: orderId,
    });

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 422);
    assert.equal(result.error, 'Related order not found for this user.');
  })
);

test(
  'addMessage reopens pending customer ticket and appends message',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const ticketId = new Types.ObjectId().toString();
    let saved = false;

    const ticket = {
      status: IssueStatus.PENDING_CUSTOMER,
      messages: [] as Array<{
        sender: Types.ObjectId;
        senderType: 'customer' | 'agent' | 'system';
        message: string;
        timestamp: Date;
        attachments: Types.ObjectId[];
      }>,
      save: async () => {
        saved = true;
      },
    };

    (
      CustomerIssueModel as { findOne: (...args: unknown[]) => unknown }
    ).findOne = async () => ticket;

    const result = await helpService.addMessage(userId, ticketId, {
      message: 'Here is an additional update from my side',
    });

    assert.equal(result.isSuccess, true);
    assert.equal(ticket.status, IssueStatus.REOPENED);
    assert.equal(ticket.messages.length, 1);
    assert.equal(saved, true);
  })
);

test(
  'addMessage rejects resolved tickets',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const ticketId = new Types.ObjectId().toString();

    (
      CustomerIssueModel as { findOne: (...args: unknown[]) => unknown }
    ).findOne = async () => ({
      status: IssueStatus.RESOLVED,
      messages: [],
      save: async () => undefined,
    });

    const result = await helpService.addMessage(userId, ticketId, {
      message: 'Can I add more details?',
    });

    assert.equal(result.isSuccess, false);
    assert.equal(result.statusCode, 422);
    assert.equal(
      result.error,
      'Cannot add messages to a closed or resolved ticket.'
    );
  })
);
