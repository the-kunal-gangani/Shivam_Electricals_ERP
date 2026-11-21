import {
  DEFAULT_CREDIT_LIMIT_PAISE,
  DealerTypeInfo
} from '../../common/business-rules.js';
import { Roles } from '../../common/permissions.js';
import { fromPaise } from './dealers.utils.js';

export function viewerOf(user) {
  return { isAdmin: user.role === Roles.ADMIN };
}

export function serializeDealer(dealer, viewer) {
  const info = DealerTypeInfo[dealer.dealerType];
  const balancePaise = dealer.balancePaise ?? 0;
  const limitPaise = dealer.creditLimitPaise ?? DEFAULT_CREDIT_LIMIT_PAISE;

  const out = {
    id: String(dealer._id),
    name: dealer.name,
    phone: dealer.phone ?? null,
    dealerType: dealer.dealerType,
    dealerTypeLabel: info.label,
    defaultRate: info.defaultRate,
    gstin: dealer.gstin ?? null,
    address: dealer.address ?? null,
    city: dealer.city ?? null,
    notes: dealer.notes ?? null,
    balance: fromPaise(balancePaise),
    creditLimit: fromPaise(limitPaise),
    availableCredit: fromPaise(limitPaise - balancePaise),
    overLimit: balancePaise > limitPaise,
    isActive: dealer.isActive
  };

  if (viewer.isAdmin) {
    out.creditLimitOverride = fromPaise(dealer.creditLimitPaise);
  }

  return out;
}

export function serializeLedgerEntry(entry) {
  return {
    id: String(entry._id),
    type: entry.type,
    amount: fromPaise(entry.amountPaise),
    balanceAfter: fromPaise(entry.balanceAfterPaise),
    note: entry.note ?? null,
    createdBy: String(entry.createdBy),
    createdAt: entry.createdAt
  };
}
