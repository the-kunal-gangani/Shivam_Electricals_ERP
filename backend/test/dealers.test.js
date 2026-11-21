import assert from 'node:assert/strict';
import test from 'node:test';
import { DEFAULT_CREDIT_LIMIT_PAISE, DealerTypes } from '../src/common/business-rules.js';
import { Roles } from '../src/common/permissions.js';
import {
  normalizePhone,
  toPaise,
  fromPaise
} from '../src/modules/dealers/dealers.utils.js';
import {
  serializeDealer,
  viewerOf
} from '../src/modules/dealers/dealers.serializer.js';
import { createDealerSchema } from '../src/modules/dealers/dealers.schemas.js';

test('dealer phone normalisation and credit paise behave correctly', () => {
  assert.equal(normalizePhone('+91 98765 43210'), '9876543210');
  assert.equal(normalizePhone('09876543210'), '9876543210');
  assert.equal(toPaise(25000), 2500000);
  assert.equal(fromPaise(2500000), 25000);
  assert.equal(DEFAULT_CREDIT_LIMIT_PAISE, 10000000);
});

test('dealer serialization hides credit override from staff', () => {
  const staff = viewerOf({ role: Roles.STAFF });
  const staffDealer = serializeDealer({
    _id: 'dealer-id',
    name: 'Ravi Traders',
    dealerType: DealerTypes.RETAIL,
    balancePaise: 10500000,
    creditLimitPaise: null,
    isActive: true
  }, staff);

  assert.equal(staffDealer.overLimit, true);
  assert.equal(staffDealer.availableCredit, -5000);
  assert.equal('creditLimitOverride' in staffDealer, false);

  const owner = viewerOf({ role: Roles.ADMIN });
  const ownerDealer = serializeDealer({
    _id: 'dealer-id',
    name: 'Ravi Traders',
    dealerType: DealerTypes.RETAIL,
    balancePaise: 10500000,
    creditLimitPaise: 12000000,
    isActive: true
  }, owner);

  assert.equal(ownerDealer.availableCredit, 15000);
  assert.equal(ownerDealer.creditLimitOverride, 120000);
});

test('dealer schema validates GST and dealer type', () => {
  const result = createDealerSchema.safeParse({
    name: 'Ravi Traders',
    dealerType: 'retail',
    phone: '9876543210',
    gstin: '24AAAAA0000A1Z5'
  });

  assert.equal(result.success, true);
});
