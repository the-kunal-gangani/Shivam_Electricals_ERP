import mongoose from 'mongoose';
import { DEFAULT_CREDIT_LIMIT_PAISE, DealerTypeInfo } from '../../common/business-rules.js';
import { Permissions, Roles } from '../../common/permissions.js';
import { getShop } from '../../common/shop.js';
import { Bill } from '../../models/bill.js';
import { Counter } from '../../models/counter.js';
import { Dealer } from '../../models/dealer.js';
import { DealerLedger } from '../../models/dealer-ledger.js';
import { Product } from '../../models/product.js';
import { escapeRegex, fromPaise, toPaise } from '../products/products.utils.js';
import { moveStock } from '../stock/stock.service.js';
import { serializeBill, serializeSummary, viewerOf } from './bills.serializer.js';
import { BillRuleError, fail, financialYear, formatNumber, istDayRange } from './bills.utils.js';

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

async function nextSeq(session, key) {
    const doc = await Counter.findOneAndUpdate(
        { _id: key },
        { $inc: { seq: 1 } },
        { upsert: true, returnDocument: 'after', session }
    ).lean();
    return doc.seq;
}

function dealerSnapshot(dealer) {
    return {
        name: dealer.name,
        phone: dealer.phone,
        dealerType: dealer.dealerType,
        gstin: dealer.gstin,
        address: dealer.address,
        city: dealer.city
    };
}

function tierRate(variant, billType) {
    const value = billType === 'retail' ? variant.retailPaise : variant.wholesalePaise;
    return value ?? null;
}

function sumTotal(items) {
    return items.every((item) => item.ratePaise !== null)
        ? items.reduce((total, item) => total + item.qty * item.ratePaise, 0)
        : null;
}

async function loadLines(inputItems) {
    const ids = [...new Set(inputItems.map((item) => item.productId))];
    const products = await Product.find({ _id: { $in: ids }, isActive: true })
        .select('name code unit variants')
        .lean();
    const byId = new Map(products.map((product) => [String(product._id), product]));

    const errors = {};
    const lines = [];
    inputItems.forEach((line, index) => {
        const product = byId.get(line.productId);
        const variant = product?.variants.find(
            (item) => String(item._id) === line.variantId && item.isActive !== false
        );
        if (!variant) {
            errors[`items.${index}`] = 'Product or variant not found';
            return;
        }
        lines.push({ line, product, variant });
    });
    return { lines, errors };
}

function snapshotItem({ line, product, variant }, ratePaise) {
    return {
        productId: product._id,
        variantId: variant._id,
        name: product.name,
        code: product.code,
        variantLabel: variant.label,
        unit: product.unit || 'pcs',
        qty: line.qty,
        ratePaise,
        amountPaise: ratePaise === null ? null : line.qty * ratePaise,
        costPaise: variant.costPaise ?? null
    };
}

async function commitFinal(session, { user, dealer, items, billType, note, draftId, enforceLimit }) {
    const fy = financialYear();
    const prefix = getShop().billPrefix;
    const billNo = formatNumber(prefix, fy, await nextSeq(session, `bill:${fy}`));
    const priced = items.map((item) => ({ ...item, amountPaise: item.qty * item.ratePaise }));
    const totalPaise = priced.reduce((total, item) => total + item.amountPaise, 0);
    const now = new Date();

    let billId;
    if (draftId) {
        const updated = await Bill.findOneAndUpdate(
            { _id: draftId, status: 'draft' },
            {
                $set: {
                    status: 'final',
                    billNo,
                    billType,
                    fy,
                    items: priced,
                    totalPaise,
                    finalizedBy: user._id,
                    finalizedAt: now
                }
            },
            { returnDocument: 'after', session }
        ).lean();
        if (!updated) throw new BillRuleError('This draft was already finalised or removed.');
        billId = updated._id;
    } else {
        const [created] = await Bill.create(
            [
                {
                    billNo,
                    status: 'final',
                    billType,
                    fy,
                    dealerId: dealer._id,
                    dealer: dealerSnapshot(dealer),
                    items: priced,
                    totalPaise,
                    note,
                    createdBy: user._id,
                    createdByRole: user.role,
                    finalizedBy: user._id,
                    finalizedAt: now
                }
            ],
            { session }
        );
        billId = created._id;
    }

    const warnings = [];
    for (const item of priced) {
        const moved = await moveStock(session, {
            productId: item.productId,
            variantId: item.variantId,
            qty: -item.qty,
            type: 'sale',
            userId: user._id,
            reference: billNo,
            billId
        });
        if (!moved) throw new BillRuleError('An item on this bill no longer exists.', 422);
        if (moved.balanceAfter < 0) {
            warnings.push({ productId: String(item.productId), variantId: String(item.variantId), name: item.name, stockQty: moved.balanceAfter });
        }
    }

    const after = await Dealer.findOneAndUpdate(
        { _id: dealer._id },
        { $inc: { balancePaise: totalPaise } },
        { returnDocument: 'after', session }
    ).lean();
    const limit = after.creditLimitPaise ?? DEFAULT_CREDIT_LIMIT_PAISE;
    if (enforceLimit && after.balancePaise > limit) {
        throw new BillRuleError('Credit limit crossed. Ask the owner to make this bill.');
    }

    await DealerLedger.create(
        [
            {
                dealerId: dealer._id,
                type: 'bill',
                amountPaise: totalPaise,
                balanceAfterPaise: after.balancePaise,
                note: billNo,
                billId,
                createdBy: user._id
            }
        ],
        { session }
    );

    return { billId, warnings, overLimit: after.balancePaise > limit };
}

async function respondWithBill(user, outcome, extra = {}) {
    const bill = await Bill.findById(outcome.billId).lean();
    return {
        data: {
            bill: serializeBill(bill, viewerOf(user)),
            warnings: outcome.warnings ?? [],
            overLimit: outcome.overLimit ?? false,
            ...extra
        }
    };
}

export async function createBill(user, input) {
    const isOwner = user.role === Roles.ADMIN;
    const held = new Set(user.permissions);

    if (!isOwner) {
        if (input.billType === 'retail') return fail(403, 'Only the owner can make retail bills.');
        if (input.items.some((item) => item.rate !== undefined)) return fail(403, 'Only the owner can set rates.');
    }

    const dealer = await Dealer.findOne({ _id: input.dealerId, isActive: true }).lean();
    if (!dealer) return fail(404, 'Dealer not found.');
    const info = DealerTypeInfo[dealer.dealerType];

    let status = input.asDraft ? 'draft' : 'final';
    let billType = input.billType ?? (info.defaultRate === 'retail' ? 'retail' : 'wholesale');
    let convertedToDraft = false;

    if (!isOwner) {
        billType = 'wholesale';
        if (status === 'final' && info.defaultRate !== 'wholesale') {
            status = 'draft';
            convertedToDraft = true;
        }
        const needed = status === 'final' ? Permissions.CREATE_WHOLESALE_BILL : Permissions.CREATE_DRAFT_BILL;
        if (!held.has(needed)) return fail(403, 'You do not have permission to create this.');
    }

    const { lines, errors } = await loadLines(input.items);
    if (Object.keys(errors).length > 0) return fail(422, 'Some items were not found.', errors);

    const staffDraft = !isOwner && status === 'draft';
    const items = lines.map((entry) => {
        let ratePaise = null;
        if (!staffDraft) {
            ratePaise = entry.line.rate !== undefined ? toPaise(entry.line.rate) : tierRate(entry.variant, billType);
            if (!isOwner) ratePaise = entry.variant.wholesalePaise ?? null;
        }
        return snapshotItem(entry, ratePaise);
    });

    if (status === 'final') {
        const missing = {};
        items.forEach((item, index) => {
            if (item.ratePaise === null) missing[`items.${index}`] = 'No rate set for this item';
        });
        if (Object.keys(missing).length > 0) return fail(422, 'Some items have no rate yet.', missing);
    }

    if (status === 'draft') {
        const fy = financialYear();
        const draftNo = formatNumber('D', fy, await nextSeq(undefined, `draft:${fy}`));
        const bill = await Bill.create({
            draftNo,
            status: 'draft',
            billType,
            fy,
            dealerId: dealer._id,
            dealer: dealerSnapshot(dealer),
            items,
            totalPaise: sumTotal(items),
            note: input.note,
            createdBy: user._id,
            createdByRole: user.role
        });
        return respondWithBill(user, { billId: bill._id }, { convertedToDraft });
    }

    try {
        const outcome = await inTransaction((session) =>
            commitFinal(session, { user, dealer, items, billType, note: input.note, enforceLimit: !isOwner })
        );
        return respondWithBill(user, outcome, { convertedToDraft });
    } catch (error) {
        if (error instanceof BillRuleError) return fail(error.status, error.message);
        throw error;
    }
}

export async function finalizeDraft(user, id, input) {
    const draft = await Bill.findOne({ _id: id, status: 'draft' }).lean();
    if (!draft) return fail(404, 'Draft not found or already finalised.');

    const dealer = await Dealer.findById(draft.dealerId).lean();
    if (!dealer) return fail(404, 'Dealer not found.');

    const known = new Set(draft.items.map((item) => String(item._id)));
    const unknown = input.rates.filter((entry) => !known.has(entry.itemId));
    if (unknown.length > 0) return fail(422, 'Some rate entries do not match this draft.', { rates: 'Unknown item' });

    const billType = input.billType ?? draft.billType;
    const overrides = new Map(input.rates.map((entry) => [entry.itemId, toPaise(entry.rate)]));

    const ids = [...new Set(draft.items.map((item) => String(item.productId)))];
    const products = await Product.find({ _id: { $in: ids } }).select('variants').lean();
    const byId = new Map(products.map((product) => [String(product._id), product]));

    const errors = {};
    const items = draft.items.map((item, index) => {
        const variant = byId
            .get(String(item.productId))
            ?.variants.find((entry) => String(entry._id) === String(item.variantId));
        let ratePaise = overrides.get(String(item._id)) ?? item.ratePaise ?? null;
        if (ratePaise === null && variant) ratePaise = tierRate(variant, billType);
        if (ratePaise === null) errors[`items.${index}`] = 'No rate set for this item';
        return {
            _id: item._id,
            productId: item.productId,
            variantId: item.variantId,
            name: item.name,
            code: item.code,
            variantLabel: item.variantLabel,
            unit: item.unit,
            qty: item.qty,
            ratePaise,
            amountPaise: ratePaise === null ? null : item.qty * ratePaise,
            costPaise: variant?.costPaise ?? item.costPaise ?? null
        };
    });
    if (Object.keys(errors).length > 0) return fail(422, 'Some items have no rate yet.', errors);

    try {
        const outcome = await inTransaction((session) =>
            commitFinal(session, { user, dealer, items, billType, note: draft.note, draftId: draft._id, enforceLimit: false })
        );
        return respondWithBill(user, outcome);
    } catch (error) {
        if (error instanceof BillRuleError) return fail(error.status, error.message);
        throw error;
    }
}

export async function cancelBill(user, id, reason) {
    try {
        const outcome = await inTransaction(async (session) => {
            const bill = await Bill.findOneAndUpdate(
                { _id: id, status: 'final' },
                { $set: { status: 'cancelled', cancelledAt: new Date(), cancelledBy: user._id, cancelReason: reason } },
                { returnDocument: 'after', session }
            ).lean();
            if (!bill) return null;

            for (const item of bill.items) {
                const moved = await moveStock(session, {
                    productId: item.productId,
                    variantId: item.variantId,
                    qty: item.qty,
                    type: 'sale_cancel',
                    userId: user._id,
                    reference: bill.billNo,
                    note: reason,
                    billId: bill._id
                });
                if (!moved) throw new BillRuleError('An item on this bill no longer exists.', 422);
            }

            const after = await Dealer.findOneAndUpdate(
                { _id: bill.dealerId },
                { $inc: { balancePaise: -bill.totalPaise } },
                { returnDocument: 'after', session }
            ).lean();

            await DealerLedger.create(
                [
                    {
                        dealerId: bill.dealerId,
                        type: 'bill_cancel',
                        amountPaise: -bill.totalPaise,
                        balanceAfterPaise: after.balancePaise,
                        note: `${bill.billNo}: ${reason}`,
                        billId: bill._id,
                        createdBy: user._id
                    }
                ],
                { session }
            );

            return { billId: bill._id };
        });

        if (!outcome) return fail(409, 'Only a finalised bill can be cancelled.');
        return respondWithBill(user, outcome);
    } catch (error) {
        if (error instanceof BillRuleError) return fail(error.status, error.message);
        throw error;
    }
}

export async function deleteDraft(user, id) {
    const filter = { _id: id, status: 'draft' };
    if (user.role !== Roles.ADMIN) filter.createdBy = user._id;
    const result = await Bill.deleteOne(filter);
    if (result.deletedCount === 0) return fail(404, 'Draft not found.');
    return { data: { deleted: true } };
}

export async function getBill(user, id) {
    const viewer = viewerOf(user);
    const filter = viewer.isAdmin ? { _id: id } : { _id: id, createdBy: user._id };
    const bill = await Bill.findOne(filter).lean();
    if (!bill) return fail(404, 'Bill not found.');
    return { data: { bill: serializeBill(bill, viewer), shop: getShop() } };
}

export async function listBills(user, query) {
    const viewer = viewerOf(user);
    const filter = {};
    if (!viewer.isAdmin) filter.createdBy = user._id;
    if (query.status) filter.status = query.status;
    if (query.dealerId) filter.dealerId = query.dealerId;
    if (query.search) {
        const pattern = new RegExp(escapeRegex(query.search), 'i');
        filter.$or = [{ billNo: pattern }, { draftNo: pattern }, { 'dealer.name': pattern }];
    }
    if (query.from || query.to) filter.createdAt = istDayRange(query.from, query.to);

    const [items, total] = await Promise.all([
        Bill.find(filter)
            .sort({ createdAt: -1, _id: -1 })
            .skip((query.page - 1) * query.limit)
            .limit(query.limit)
            .lean(),
        Bill.countDocuments(filter)
    ]);

    return { data: { items: items.map(serializeSummary), page: query.page, limit: query.limit, total } };
}

export async function dealerReference(user, dealerId) {
    const dealer = await Dealer.findById(dealerId).lean();
    if (!dealer) return fail(404, 'Dealer not found.');

    const showRates = user.role === Roles.ADMIN || DealerTypeInfo[dealer.dealerType].defaultRate === 'wholesale';

    const bills = await Bill.find({ dealerId, status: 'final' })
        .sort({ finalizedAt: -1, _id: -1 })
        .limit(10)
        .select('billNo finalizedAt items')
        .lean();

    const lastRates = [];
    const seen = new Set();
    for (const bill of bills) {
        for (const item of bill.items) {
            const key = String(item.variantId);
            if (seen.has(key)) continue;
            seen.add(key);
            lastRates.push({
                productId: String(item.productId),
                variantId: key,
                rate: showRates ? fromPaise(item.ratePaise) : null,
                billNo: bill.billNo,
                date: bill.finalizedAt
            });
        }
    }

    const last = bills[0];
    return {
        data: {
            lastBill: last
                ? {
                    billNo: last.billNo,
                    date: last.finalizedAt,
                    items: last.items.map((item) => ({
                        productId: String(item.productId),
                        variantId: String(item.variantId),
                        name: item.name,
                        variantLabel: item.variantLabel ?? null,
                        qty: item.qty,
                        rate: showRates ? fromPaise(item.ratePaise) : null
                    }))
                }
                : null,
            lastRates
        }
    };
}

export function shopDetails() {
    const { name, address, phone, billTitle } = getShop();
    return { data: { name, address, phone, billTitle } };
}