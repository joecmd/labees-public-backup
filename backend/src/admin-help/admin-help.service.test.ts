import assert from 'node:assert/strict';
import { test } from 'node:test';
import { CustomerIssueModel, FileModel, UserModel } from '@/entities';
import {
  IssuePriority,
  IssueStatus,
  IssueType,
} from '@/shared/constants/issues';
import { Types } from 'mongoose';
import { adminHelpService } from './admin-help.service';

const originalIssueFind = CustomerIssueModel.find;
const originalIssueCountDocuments = CustomerIssueModel.countDocuments;
const originalIssueFindById = CustomerIssueModel.findById;
const originalIssueFindByIdAndUpdate = CustomerIssueModel.findByIdAndUpdate;
const originalFileFind = FileModel.find;
const originalUserFindOne = UserModel.findOne;

function restoreAllMocks() {
  (CustomerIssueModel as { find: typeof CustomerIssueModel.find }).find =
    originalIssueFind;
  (
    CustomerIssueModel as {
      countDocuments: typeof CustomerIssueModel.countDocuments;
    }
  ).countDocuments = originalIssueCountDocuments;
  (
    CustomerIssueModel as { findById: typeof CustomerIssueModel.findById }
  ).findById = originalIssueFindById;
  (
    CustomerIssueModel as {
      findByIdAndUpdate: typeof CustomerIssueModel.findByIdAndUpdate;
    }
  ).findByIdAndUpdate = originalIssueFindByIdAndUpdate;

  (FileModel as { find: typeof FileModel.find }).find = originalFileFind;
  (UserModel as { findOne: typeof UserModel.findOne }).findOne =
    originalUserFindOne;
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

function makeIssue(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    ticketNumber: 'TKT-260416-ABCD12',
    customer: {
      _id: new Types.ObjectId(),
      fullName: 'John Customer',
      email: 'john@example.com',
    },
    assignedAgent: {
      _id: new Types.ObjectId(),
      fullName: 'Agent One',
      email: 'agent@example.com',
    },
    type: IssueType.ORDER_RELATED,
    priority: IssuePriority.MEDIUM,
    status: IssueStatus.OPEN,
    subject: 'Order issue',
    description: 'Need help with this order',
    relatedOrder: new Types.ObjectId(),
    relatedProduct: new Types.ObjectId(),
    customerPhone: '+20123456789',
    expectedResolutionDate: new Date(Date.now() - 3600 * 1000),
    actualResolutionDate: undefined,
    resolution: undefined,
    resolutionNotes: undefined,
    messages: [
      {
        sender: new Types.ObjectId(),
        senderType: 'customer' as const,
        message: 'Please help',
        timestamp: new Date('2026-04-16T10:00:00.000Z'),
        attachments: [],
      },
    ],
    wasEscalated: false,
    escalationReason: undefined,
    escalatedTo: undefined,
    escalatedAt: undefined,
    tags: ['order'],
    createdAt: new Date('2026-04-16T10:00:00.000Z'),
    updatedAt: new Date('2026-04-16T10:00:00.000Z'),
    closedAt: undefined,
    ...overrides,
  };
}

function makeFindChain(items: unknown[]) {
  return {
    populate: () => ({
      populate: () => ({
        sort: () => ({
          skip: () => ({
            limit: () => ({
              lean: async () => items,
            }),
          }),
        }),
      }),
    }),
  };
}

function makeFindByIdLeanChain(item: unknown) {
  return {
    populate: () => ({
      populate: () => ({
        lean: async () => item,
      }),
    }),
  };
}

function makeFindByIdAndUpdateChain(item: unknown) {
  return {
    populate: () => ({
      populate: () => ({
        lean: async () => item,
      }),
    }),
  };
}

function makeSelectResult<T>(value: T) {
  return {
    select: async () => value,
  };
}

test(
  'listTickets returns paginated admin help tickets',
  withRestoredMocks(async () => {
    const issue = makeIssue();

    (CustomerIssueModel as { find: (...args: unknown[]) => unknown }).find =
      () => makeFindChain([issue]);

    (
      CustomerIssueModel as {
        countDocuments: (...args: unknown[]) => unknown;
      }
    ).countDocuments = async () => 1;

    const result = await adminHelpService.listTickets({
      page: 1,
      limit: 20,
      overdue: true,
    });

    assert.equal(result.tickets.length, 1);
    assert.equal(result.tickets[0].ticketNumber, 'TKT-260416-ABCD12');
    assert.equal(result.tickets[0].isOverdue, true);
    assert.equal(result.tickets[0].customer.fullName, 'John Customer');
    assert.deepEqual(result.pagination, {
      currentPage: 1,
      totalPages: 1,
      totalItems: 1,
      limit: 20,
    });
  })
);

test(
  'getTicket maps message attachment URLs for admin view',
  withRestoredMocks(async () => {
    const ticketId = new Types.ObjectId().toString();
    const fileId = new Types.ObjectId();
    const issue = makeIssue({
      _id: new Types.ObjectId(ticketId),
      messages: [
        {
          sender: new Types.ObjectId(),
          senderType: 'customer' as const,
          message: 'Please review attached screenshot',
          timestamp: new Date('2026-04-16T10:30:00.000Z'),
          attachments: [fileId],
        },
      ],
    });

    (
      CustomerIssueModel as { findById: (...args: unknown[]) => unknown }
    ).findById = () => makeFindByIdLeanChain(issue);

    (FileModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeSelectResult([
        {
          _id: fileId,
          url: 'https://cdn.labees.com/help/admin-ticket-attachment.jpg',
        },
      ]);

    const result = await adminHelpService.getTicket(ticketId);

    assert.equal(result.id, ticketId);
    assert.equal(result.messages.length, 1);
    assert.deepEqual(result.messages[0].attachmentUrls, [
      'https://cdn.labees.com/help/admin-ticket-attachment.jpg',
    ]);
  })
);

test(
  'assignAgent assigns ticket to valid agent',
  withRestoredMocks(async () => {
    const ticketId = new Types.ObjectId().toString();
    const agentId = new Types.ObjectId().toString();
    const updatedIssue = makeIssue({
      _id: new Types.ObjectId(ticketId),
      assignedAgent: {
        _id: new Types.ObjectId(agentId),
        fullName: 'Assigned Agent',
        email: 'assigned@example.com',
      },
    });

    (UserModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () => ({ _id: new Types.ObjectId(agentId) });

    (
      CustomerIssueModel as {
        findByIdAndUpdate: (...args: unknown[]) => unknown;
      }
    ).findByIdAndUpdate = () => makeFindByIdAndUpdateChain(updatedIssue);

    const result = await adminHelpService.assignAgent(ticketId, {
      agentId,
    });

    assert.equal(result.id, ticketId);
    assert.equal(result.assignedAgentId, agentId);
  })
);

test(
  'updateStatus escalates ticket and records escalation metadata',
  withRestoredMocks(async () => {
    const ticketId = new Types.ObjectId().toString();
    const escalatedTo = new Types.ObjectId().toString();
    let capturedSetPayload: Record<string, unknown> | null = null;

    (UserModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () => ({ _id: new Types.ObjectId(escalatedTo) });

    (
      CustomerIssueModel as {
        findByIdAndUpdate: (...args: unknown[]) => unknown;
      }
    ).findByIdAndUpdate = (_id: unknown, payload: unknown) => {
      capturedSetPayload =
        (payload as { $set?: Record<string, unknown> }).$set || null;
      return makeFindByIdAndUpdateChain(
        makeIssue({
          _id: new Types.ObjectId(ticketId),
          status: IssueStatus.ESCALATED,
          wasEscalated: true,
          escalationReason: 'Needs senior investigation',
          escalatedTo: new Types.ObjectId(escalatedTo),
        })
      );
    };

    const result = await adminHelpService.updateStatus(ticketId, {
      status: IssueStatus.ESCALATED,
      escalationReason: 'Needs senior investigation',
      escalatedTo,
    });

    assert.ok(capturedSetPayload);
    const payloadSet = capturedSetPayload as {
      wasEscalated?: boolean;
      escalationReason?: string;
    };

    assert.equal(result.status, IssueStatus.ESCALATED);
    assert.equal(payloadSet.wasEscalated, true);
    assert.equal(payloadSet.escalationReason, 'Needs senior investigation');
  })
);

test(
  'addAgentMessage appends message and transitions open to in_progress',
  withRestoredMocks(async () => {
    const ticketId = new Types.ObjectId().toString();
    const agentId = new Types.ObjectId().toString();
    let saved = false;
    let findByIdCalls = 0;

    const mutableIssue = {
      status: IssueStatus.OPEN,
      messages: [] as Array<{
        sender: Types.ObjectId;
        senderType: 'customer' | 'agent' | 'system';
        message: string;
        timestamp: Date;
        attachments?: Types.ObjectId[];
      }>,
      save: async () => {
        saved = true;
      },
    };

    (
      CustomerIssueModel as { findById: (...args: unknown[]) => unknown }
    ).findById = () => {
      findByIdCalls += 1;

      if (findByIdCalls === 1) {
        return Promise.resolve(mutableIssue);
      }

      return makeFindByIdLeanChain(
        makeIssue({
          _id: new Types.ObjectId(ticketId),
          status: IssueStatus.IN_PROGRESS,
          assignedAgent: {
            _id: new Types.ObjectId(agentId),
            fullName: 'Agent Name',
            email: 'agent@example.com',
          },
        })
      );
    };

    const result = await adminHelpService.addAgentMessage(ticketId, agentId, {
      message: 'We are currently investigating your issue.',
    });

    assert.equal(result.status, IssueStatus.IN_PROGRESS);
    assert.equal(mutableIssue.messages.length, 1);
    assert.equal(mutableIssue.status, IssueStatus.IN_PROGRESS);
    assert.equal(saved, true);
  })
);
