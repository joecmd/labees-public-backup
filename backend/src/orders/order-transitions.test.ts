import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  isValidSystemStatusTransition,
  isValidVendorStatusTransition,
  OrderStatus,
} from '../shared/constants/orders';

// --- Vendor transitions -------------------------------------------------

test('vendor can accept a pending order (pending -> preparing)', () => {
  assert.equal(
    isValidVendorStatusTransition(OrderStatus.PENDING, OrderStatus.PREPARING),
    true
  );
});

test('vendor can decline a pending order (pending -> cancelled)', () => {
  assert.equal(
    isValidVendorStatusTransition(OrderStatus.PENDING, OrderStatus.CANCELLED),
    true
  );
});

test('vendor can hand off to delivery (preparing -> out_for_delivery)', () => {
  assert.equal(
    isValidVendorStatusTransition(
      OrderStatus.PREPARING,
      OrderStatus.OUT_FOR_DELIVERY
    ),
    true
  );
});

test('vendor CANNOT mark delivered (out_for_delivery -> delivered) — system-only', () => {
  // This was the root cause of the "Delivered gives failed" bug: the vendor map
  // had OUT_FOR_DELIVERY: [] so the transition was rejected. It must remain
  // vendor-forbidden, but now be reachable by the system instead.
  assert.equal(
    isValidVendorStatusTransition(
      OrderStatus.OUT_FOR_DELIVERY,
      OrderStatus.DELIVERED
    ),
    false
  );
});

// --- System transitions (ShipBee poller / mock driver) ------------------

test('system can complete delivery (out_for_delivery -> delivered)', () => {
  assert.equal(
    isValidSystemStatusTransition(
      OrderStatus.OUT_FOR_DELIVERY,
      OrderStatus.DELIVERED
    ),
    true
  );
});

test('system can advance preparing -> out_for_delivery', () => {
  assert.equal(
    isValidSystemStatusTransition(
      OrderStatus.PREPARING,
      OrderStatus.OUT_FOR_DELIVERY
    ),
    true
  );
});

test('no transitions out of terminal states (delivered / cancelled)', () => {
  assert.equal(
    isValidVendorStatusTransition(OrderStatus.DELIVERED, OrderStatus.PREPARING),
    false
  );
  assert.equal(
    isValidSystemStatusTransition(OrderStatus.DELIVERED, OrderStatus.CANCELLED),
    false
  );
  assert.equal(
    isValidVendorStatusTransition(OrderStatus.CANCELLED, OrderStatus.PREPARING),
    false
  );
});
