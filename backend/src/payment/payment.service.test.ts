import assert from 'node:assert/strict';
import { test } from 'node:test';
import { OrderModel, PaymentModel } from '@/entities';
import { PaymentMethod, PaymentStatus } from '@/shared/constants/payment';
import { Types } from 'mongoose';
import { paymentService } from './payment.service';

const originalOrderFindOne = OrderModel.findOne;
const originalPaymentFind = PaymentModel.find;
const originalPaymentFindOne = PaymentModel.findOne;
const originalPaymentCreate = PaymentModel.create;
const originalPaymentCountDocuments = PaymentModel.countDocuments;

function restoreAllMocks() {
  (OrderModel as { findOne: typeof OrderModel.findOne }).findOne =
    originalOrderFindOne;
  (PaymentModel as { find: typeof PaymentModel.find }).find =
    originalPaymentFind;
  (PaymentModel as { findOne: typeof PaymentModel.findOne }).findOne =
    originalPaymentFindOne;
  (PaymentModel as { create: typeof PaymentModel.create }).create =
    originalPaymentCreate;
  (
    PaymentModel as {
      countDocuments: typeof PaymentModel.countDocuments;
    }
  ).countDocuments = originalPaymentCountDocuments;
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

function makePayment(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    order: new Types.ObjectId(),
    customer: new Types.ObjectId(),
    amount: 550,
    currency: 'EGP',
    method: PaymentMethod.CARD,
    status: PaymentStatus.PROCESSING,
    provider: 'mock_gateway',
    createdAt: new Date('2026-04-16T10:00:00.000Z'),
    updatedAt: new Date('2026-04-16T10:00:00.000Z'),
    ...overrides,
  };
}

function makePaymentFindChain(items: unknown[]) {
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

function makeOrderFindOneSelectLeanResult(value: unknown) {
  return {
    select: () => ({
      lean: async () => value,
    }),
  };
}

function makeFindOneLeanResult(value: unknown) {
  return {
    lean: async () => value,
  };
}

type MutablePaymentDocument = {
  _id: Types.ObjectId;
  order: Types.ObjectId;
  customer: Types.ObjectId;
  amount: number;
  currency: string;
  method: (typeof PaymentMethod)[keyof typeof PaymentMethod];
  status: (typeof PaymentStatus)[keyof typeof PaymentStatus];
  provider: string;
  providerTransactionId?: string;
  failureReason?: string;
  paidAt?: Date;
  createdAt: Date;
  updatedAt: Date;
  save: () => Promise<void>;
  toObject: () => {
    _id: Types.ObjectId;
    order: Types.ObjectId;
    customer: Types.ObjectId;
    amount: number;
    currency: string;
    method: (typeof PaymentMethod)[keyof typeof PaymentMethod];
    status: (typeof PaymentStatus)[keyof typeof PaymentStatus];
    provider: string;
    providerTransactionId?: string;
    failureReason?: string;
    paidAt?: Date;
    createdAt: Date;
    updatedAt: Date;
  };
};

function makeMutablePayment(
  overrides: Partial<MutablePaymentDocument> = {}
): MutablePaymentDocument {
  const payment: MutablePaymentDocument = {
    _id: new Types.ObjectId(),
    order: new Types.ObjectId(),
    customer: new Types.ObjectId(),
    amount: 550,
    currency: 'EGP',
    method: PaymentMethod.CARD,
    status: PaymentStatus.PROCESSING,
    provider: 'mock_gateway',
    createdAt: new Date('2026-04-16T10:00:00.000Z'),
    updatedAt: new Date('2026-04-16T10:00:00.000Z'),
    save: async () => undefined,
    toObject: () => {
      return {
        _id: payment._id,
        order: payment.order,
        customer: payment.customer,
        amount: payment.amount,
        currency: payment.currency,
        method: payment.method,
        status: payment.status,
        provider: payment.provider,
        providerTransactionId: payment.providerTransactionId,
        failureReason: payment.failureReason,
        paidAt: payment.paidAt,
        createdAt: payment.createdAt,
        updatedAt: payment.updatedAt,
      };
    },
  };

  Object.assign(payment, overrides);

  return payment;
}

test(
  'listUserPayments returns paginated payments',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const payment = makePayment();

    (PaymentModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makePaymentFindChain([payment]);

    (
      PaymentModel as {
        countDocuments: (...args: unknown[]) => unknown;
      }
    ).countDocuments = async () => 1;

    const result = await paymentService.listUserPayments(userId, {
      page: 1,
      limit: 20,
    });

    assert.equal(result.payments.length, 1);
    assert.equal(result.payments[0].id, payment._id.toString());
    assert.deepEqual(result.pagination, {
      currentPage: 1,
      totalPages: 1,
      totalItems: 1,
      limit: 20,
    });
  })
);

test(
  'createPaymentIntent creates payment for card method',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const orderId = new Types.ObjectId().toString();
    let created = false;

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne = () =>
      makeOrderFindOneSelectLeanResult({
        _id: new Types.ObjectId(orderId),
        customer: new Types.ObjectId(userId),
        total: 950,
      });

    (PaymentModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () => makeFindOneLeanResult(null);

    (PaymentModel as { create: (...args: unknown[]) => unknown }).create =
      async () => {
        created = true;
        return makePayment({
          order: new Types.ObjectId(orderId),
          customer: new Types.ObjectId(userId),
          amount: 950,
        });
      };

    const result = await paymentService.createPaymentIntent(userId, {
      orderId,
      method: PaymentMethod.CARD,
    });

    assert.equal(created, true);
    assert.equal(result.payment.amount, 950);
    assert.equal(result.requiresAction, true);
    assert.ok(result.clientSecret?.startsWith('pi_'));
  })
);

test(
  'createPaymentIntent returns existing processing payment intent',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const orderId = new Types.ObjectId().toString();

    (OrderModel as { findOne: (...args: unknown[]) => unknown }).findOne = () =>
      makeOrderFindOneSelectLeanResult({
        _id: new Types.ObjectId(orderId),
        customer: new Types.ObjectId(userId),
        total: 950,
      });

    (PaymentModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      () =>
        makeFindOneLeanResult(
          makePayment({
            order: new Types.ObjectId(orderId),
            customer: new Types.ObjectId(userId),
            method: PaymentMethod.CARD,
            status: PaymentStatus.PROCESSING,
          })
        );

    const result = await paymentService.createPaymentIntent(userId, {
      orderId,
      method: PaymentMethod.CARD,
    });

    assert.equal(result.payment.status, PaymentStatus.PROCESSING);
    assert.equal(result.requiresAction, true);
    assert.ok(result.clientSecret?.startsWith('pi_'));
  })
);

test(
  'markPaymentPaid updates payment state to paid',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const payment = makeMutablePayment({
      customer: new Types.ObjectId(userId),
      status: PaymentStatus.PROCESSING,
    });

    (PaymentModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () => payment;

    const result = await paymentService.markPaymentPaid(
      userId,
      payment._id.toString(),
      {
        providerTransactionId: 'txn_123456',
      }
    );

    assert.equal(result.status, PaymentStatus.PAID);
    assert.equal(result.providerTransactionId, 'txn_123456');
  })
);

test(
  'markPaymentFailed sets failure reason',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const payment = makeMutablePayment({
      customer: new Types.ObjectId(userId),
      status: PaymentStatus.PROCESSING,
    });

    (PaymentModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () => payment;

    const result = await paymentService.markPaymentFailed(
      userId,
      payment._id.toString(),
      {
        reason: 'Card authorization failed',
      }
    );

    assert.equal(result.status, PaymentStatus.FAILED);
    assert.equal(result.failureReason, 'Card authorization failed');
  })
);

test(
  'markPaymentFailed rejects already paid payments',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const payment = makeMutablePayment({
      customer: new Types.ObjectId(userId),
      status: PaymentStatus.PAID,
    });

    (PaymentModel as { findOne: (...args: unknown[]) => unknown }).findOne =
      async () => payment;

    await assert.rejects(
      () =>
        paymentService.markPaymentFailed(userId, payment._id.toString(), {
          reason: 'forced failure',
        }),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 422);
        assert.equal(e.message, 'Cannot fail an already paid payment');
        return true;
      }
    );
  })
);
