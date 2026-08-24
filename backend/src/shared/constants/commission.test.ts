import assert from 'node:assert/strict';
import test from 'node:test';
import {
  CommissionPlan,
  CommissionRateByPlan,
  DEFAULT_COMMISSION_PLAN,
  DEFAULT_COMMISSION_RATE,
} from './commission';

test('the testing default commission plan is zero percent', () => {
  assert.equal(CommissionPlan.TIER_0, 'tier_0');
  assert.equal(CommissionRateByPlan[CommissionPlan.TIER_0], 0);
  assert.equal(DEFAULT_COMMISSION_PLAN, CommissionPlan.TIER_0);
  assert.equal(DEFAULT_COMMISSION_RATE, 0);
});
