import assert from 'node:assert/strict';
import test from 'node:test';
import {
  calculateSettlementValues,
  settlementMonthRange,
} from './settlement-calculation';

test('uses immutable commission and payout snapshots when available', () => {
  const result = calculateSettlementValues(
    [
      {
        subtotal: 1000,
        commissionRate: 0.25,
        commissionAmount: 100,
        vendorPayout: 900,
      },
    ],
    90
  );
  assert.deepEqual(result, {
    grossSales: 1000,
    commissionAmount: 100,
    refundDeduction: 90,
    amountDue: 810,
  });
});

test('falls back to the order commission rate and rounds QAR values', () => {
  const result = calculateSettlementValues(
    [{ subtotal: 99.99, commissionRate: 0.15 }],
    0
  );
  assert.deepEqual(result, {
    grossSales: 99.99,
    commissionAmount: 15,
    refundDeduction: 0,
    amountDue: 84.99,
  });
});

test('never creates a negative amount due after refunds', () => {
  const result = calculateSettlementValues(
    [{ subtotal: 100, commissionRate: 0.1 }],
    120
  );
  assert.equal(result.amountDue, 0);
});

test('creates an exclusive UTC month range', () => {
  const range = settlementMonthRange('2026-07');
  assert.equal(range.start.toISOString(), '2026-07-01T00:00:00.000Z');
  assert.equal(range.end.toISOString(), '2026-08-01T00:00:00.000Z');
});
