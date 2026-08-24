import assert from 'node:assert/strict';
import { test } from 'node:test';
import { Types } from 'mongoose';
import { BrandModel, OrderModel } from '../entities';
import { OrderStatus } from '../shared/constants/orders';
import { adminDashboardService } from './admin-dashboard.service';

const originalBrandFindOne = BrandModel.findOne;
const originalOrderFind = OrderModel.find;

function restore() {
  (BrandModel as { findOne: typeof BrandModel.findOne }).findOne =
    originalBrandFindOne;
  (OrderModel as { find: typeof OrderModel.find }).find = originalOrderFind;
}

// Minimal chainable lean() stub.
function leanReturning(value: unknown) {
  return { lean: async () => value } as never;
}

test('vendor sales chart counts delivered orders by subtotal in the delivery period', async () => {
  const brandId = new Types.ObjectId();
  let capturedFilter: Record<string, unknown> | undefined;

  (BrandModel as { findOne: typeof BrandModel.findOne }).findOne = (() => ({
    sort: () => ({
      select: () => ({ lean: async () => ({ _id: brandId }) }),
    }),
  })) as never;

  (OrderModel as { find: typeof OrderModel.find }).find = ((
    filter: Record<string, unknown>
  ) => {
    capturedFilter = filter;
    // Bucket both orders into the START of the requested delivery range so they
    // land in the current period regardless of when the test runs. Revenue must
    // sum subtotals (150), never totals (200, which includes shipping).
    const rangeStart = (filter.deliveredAt as { $gte: Date } | undefined)?.$gte;
    const bucketDate = rangeStart
      ? new Date(rangeStart.getTime() + 60_000)
      : rangeStart;
    return leanReturning([
      {
        _id: new Types.ObjectId(),
        subtotal: 100,
        total: 130,
        createdAt: new Date('2025-01-01T00:00:00.000Z'),
        deliveredAt: bucketDate,
        status: OrderStatus.DELIVERED,
        brand: brandId,
        items: [{ quantity: 2 }],
      },
      {
        _id: new Types.ObjectId(),
        subtotal: 50,
        total: 70,
        createdAt: new Date('2025-01-02T00:00:00.000Z'),
        deliveredAt: bucketDate,
        status: OrderStatus.DELIVERED,
        brand: brandId,
        items: [{ quantity: 1 }],
      },
    ]);
  }) as never;

  try {
    const result = await adminDashboardService.getVendorDashboardSalesChart(
      new Types.ObjectId().toString()
    );

    // Revenue is recognized when delivery completes, not when the order was
    // originally placed.
    assert.equal(capturedFilter?.status, OrderStatus.DELIVERED);
    assert.ok(capturedFilter?.deliveredAt, 'should filter by delivery range');
    assert.equal(capturedFilter?.createdAt, undefined);

    // Sales total across all buckets must equal the sum of SUBTOTALS (150),
    // proving shipping (total-subtotal = 50) is excluded.
    const totalSales = result.data.reduce((sum, d) => sum + d.sales, 0);
    assert.equal(totalSales, 150);

    const totalOrderCount = result.data.reduce(
      (sum, d) => sum + d.orderCount,
      0
    );
    assert.equal(totalOrderCount, 2);
  } finally {
    restore();
  }
});
