import mongoose from 'mongoose';
import {
  DealerTypeInfo,
  DEFAULT_CREDIT_LIMIT_PAISE,
  dealerTypeValues
} from '../../common/business-rules.js';
import { Dealer } from '../../models/dealer.js';
import { DealerLedger } from '../../models/dealer-ledger.js';
import { writeAuditLog } from '../../middleware/audit.js';
import {
  fail,
  fromPaise,
  normalizePhone,
  searchClauses,
  toPaise
} from './dealers.utils.js';
import {
  serializeDealer,
  serializeLedgerEntry,
  viewerOf
} from './dealers.serializer.js';

const ADMIN_ONLY_FIELDS = ['dealerType', 'creditLimit', 'isActive'];

async function inTransaction(work) {
  const session = await mongoose.startSession();
  try {
    let result;
    await session.withTransaction(async () => {
      result = await work(session);
    });
    return result;
  } finally {
    await session.endSession();
  }
}

function isDuplicateKey(error) {
  return error?.code === 11000;
}

const PHONE_TAKEN = fail(409, 'A dealer with this phone number already exists.', {
  phone: 'Already in use'
});

export function listTypes() {
  return {
    data: {
      types: dealerTypeValues.map((value) => ({
        value,
        label: DealerTypeInfo[value].label,
        defaultRate: DealerTypeInfo[value].defaultRate
      })),
      defaultCreditLimit: fromPaise(DEFAULT_CREDIT_LIMIT_PAISE)
    }
  };
}

export async function listDealers(user, query) {
  const viewer = viewerOf(user);
  const filter = {};

  if (!(viewer.isAdmin && query.includeInactive)) filter.isActive = true;
  if (query.dealerType) filter.dealerType = query.dealerType;
  if (query.owing) filter.balancePaise = { $gt: 0 };

  const clauses = searchClauses(query.search);
  if (clauses.length > 0) filter.$and = clauses;

  const [items, total] = await Promise.all([
    Dealer.find(filter)
      .sort({ name: 1, _id: 1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit)
      .lean(),
    Dealer.countDocuments(filter)
  ]);

  return {
    data: {
      items: items.map((item) => serializeDealer(item, viewer)),
      page: query.page,
      limit: query.limit,
      total
    }
  };
}

export async function getDealer(user, id) {
  const viewer = viewerOf(user);
  const filter = viewer.isAdmin ? { _id: id } : { _id: id, isActive: true };
  const dealer = await Dealer.findOne(filter).lean();
  if (!dealer) return fail(404, 'Dealer not found.');
  return { data: serializeDealer(dealer, viewer) };
}

export async function createDealer(user, input) {
  const viewer = viewerOf(user);

  if (input.creditLimit !== undefined && !viewer.isAdmin) {
    return fail(403, 'Only the owner can set a credit limit.');
  }

  let phone;
  if (input.phone !== undefined) {
    phone = normalizePhone(input.phone);
    if (!phone) {
      return fail(422, 'Please check the highlighted fields.', {
        phone: 'Enter a valid 10-digit mobile number'
      });
    }
  }

  try {
    const dealer = await Dealer.create({
      name: input.name,
      phone,
      dealerType: input.dealerType,
      gstin: input.gstin,
      address: input.address,
      city: input.city,
      notes: input.notes,
      creditLimitPaise:
        input.creditLimit === undefined || input.creditLimit === null
          ? null
          : toPaise(input.creditLimit)
    });

    await writeAuditLog({
      actorId: user._id,
      actorRole: user.role,
      action: 'dealer.create',
      entity: 'dealer',
      entityId: String(dealer._id),
      after: {
        name: dealer.name,
        phone: dealer.phone,
        dealerType: dealer.dealerType,
        creditLimitPaise: dealer.creditLimitPaise
      }
    });

    return getDealer(user, String(dealer._id));
  } catch (error) {
    if (isDuplicateKey(error)) return PHONE_TAKEN;
    throw error;
  }
}

export async function updateDealer(user, id, patch) {
  const viewer = viewerOf(user);

  if (!viewer.isAdmin && ADMIN_ONLY_FIELDS.some((field) => patch[field] !== undefined)) {
    return fail(403, 'Only the owner can change the type, credit limit or active status.');
  }

  let phone;
  if (patch.phone !== undefined) {
    phone = normalizePhone(patch.phone);
    if (!phone) {
      return fail(422, 'Please check the highlighted fields.', {
        phone: 'Enter a valid 10-digit mobile number'
      });
    }
  }

  const dealer = await Dealer.findById(id);
  if (!dealer) return fail(404, 'Dealer not found.');

  const before = {
    name: dealer.name,
    phone: dealer.phone,
    gstin: dealer.gstin,
    dealerType: dealer.dealerType,
    creditLimitPaise: dealer.creditLimitPaise,
    isActive: dealer.isActive
  };

  for (const field of ['name', 'gstin', 'address', 'city', 'notes', 'dealerType', 'isActive']) {
    if (patch[field] !== undefined) dealer[field] = patch[field];
  }
  if (phone !== undefined) dealer.phone = phone;
  if (patch.creditLimit !== undefined) {
    dealer.creditLimitPaise =
      patch.creditLimit === null ? null : toPaise(patch.creditLimit);
  }

  try {
    await dealer.save();
  } catch (error) {
    if (isDuplicateKey(error)) return PHONE_TAKEN;
    throw error;
  }

  await writeAuditLog({
    actorId: user._id,
    actorRole: user.role,
    action: 'dealer.update',
    entity: 'dealer',
    entityId: String(dealer._id),
    before,
    after: {
      name: dealer.name,
      phone: dealer.phone,
      gstin: dealer.gstin,
      dealerType: dealer.dealerType,
      creditLimitPaise: dealer.creditLimitPaise,
      isActive: dealer.isActive
    }
  });

  return getDealer(user, id);
}

async function postLedgerEntry(user, id, type, amountPaise, note) {
  const outcome = await inTransaction(async (session) => {
    const updated = await Dealer.findOneAndUpdate(
      { _id: id },
      { $inc: { balancePaise: amountPaise } },
      { returnDocument: 'after', session }
    );
    if (!updated) return fail(404, 'Dealer not found.');

    await DealerLedger.create(
      [
        {
          dealerId: id,
          type,
          amountPaise,
          balanceAfterPaise: updated.balancePaise,
          note,
          createdBy: user._id
        }
      ],
      { session }
    );

    return { data: true };
  });

  if (outcome.error) return outcome;

  await writeAuditLog({
    actorId: user._id,
    actorRole: user.role,
    action: type === 'opening' ? 'dealer.opening_balance' : 'dealer.adjustment',
    entity: 'dealer',
    entityId: String(id),
    metadata: { amountPaise, note }
  });

  return getDealer(user, id);
}

export async function setOpeningBalance(user, id, input) {
  try {
    return await postLedgerEntry(
      user,
      id,
      'opening',
      toPaise(input.amount),
      input.note ?? 'Opening balance'
    );
  } catch (error) {
    if (isDuplicateKey(error)) {
      return fail(
        409,
        'The opening balance was already set. Use an adjustment to correct it.'
      );
    }
    throw error;
  }
}

export async function addAdjustment(user, id, input) {
  return postLedgerEntry(
    user,
    id,
    'adjustment',
    toPaise(input.amount),
    input.note
  );
}

export async function listLedger(id, query) {
  const exists = await Dealer.exists({ _id: id });
  if (!exists) return fail(404, 'Dealer not found.');

  const filter = { dealerId: id };
  const [items, total] = await Promise.all([
    DealerLedger.find(filter)
      .sort({ createdAt: -1, _id: -1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit)
      .lean(),
    DealerLedger.countDocuments(filter)
  ]);

  return {
    data: {
      items: items.map(serializeLedgerEntry),
      page: query.page,
      limit: query.limit,
      total
    }
  };
}
