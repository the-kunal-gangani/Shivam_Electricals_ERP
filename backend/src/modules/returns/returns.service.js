import mongoose from 'mongoose';
import { nextSeq } from '../../common/sequence.js';
import { Bill } from '../../models/bill.js';
import { Dealer } from '../../models/dealer.js';
import { DealerLedger } from '../../models/dealer-ledger.js';
import { Product } from '../../models/product.js';
import { SalesReturn } from '../../models/sales-return.js';
import { BillRuleError, fail, financialYear, formatNumber } from '../bills/bills.utils.js';
import { fromPaise, toPaise } from '../products/products.utils.js';
import { moveStock } from '../stock/stock.service.js';
import { serializeReturn } from './returns.serializer.js';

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

async function loadVariants(lines) {
    const ids = [...new Set(lines.map((line) => line.productId))];
    const products = await Product.find({ _id: { $in: ids } })
        .select('name code variants._id variants.label')
        .lean();
    const byId = new Map(products.map((product) => [String(product._id), product]));

    const errors = {};
    const found = [];
    lines.forEach((line, index) => {
        const product = byId.get(line.productId);
        const variant = product?.variants.find((entry) => String(entry._id) === line.variantId);
        if (!variant) {
            errors[index] = 'Product or variant not found';
            return;
        }
        found.push({ line, product, variant });
    });
    return { found, errors };
}

function lineFields({ line, product, variant }) {
    return {
        productId: product._id,
        variantId: variant._id,
        name: product.name,
        code: product.code,
        variantLabel: variant.label,
        qty: line.qty
    };
}

export async function recordReturn(user, input) {
    const dealer = await Dealer.findOne({ _id: input.dealerId, isActive: true }).lean();
    if (!dealer) return fail(404, 'Dealer not found.');

    let bill = null;
    if (input.billId) {
        bill = await Bill.findOne({ _id: input.billId, status: 'final' }).lean();
        if (!bill || String(bill.dealerId) !== input.dealerId) {
            return fail(422, 'That bill does not belong to this dealer.', { billId: 'Not a final bill of this dealer' });
        }
    }

    const returned = await loadVariants(input.items);
    const errors = {};
    for (const [index, message] of Object.entries(returned.errors)) errors[`items.${index}`] = message;

    let replacement = { found: [] };
    if (input.outcome === 'replacement') {
        replacement = await loadVariants(input.replacementItems);
        for (const [index, message] of Object.entries(replacement.errors)) errors[`replacementItems.${index}`] = message;
    }
    if (Object.keys(errors).length > 0) return fail(422, 'Some items were not found.', errors);

    const alreadyReturned = new Map();
    if (bill) {
        const previous = await SalesReturn.find({ billId: bill._id }).select('items.variantId items.qty').lean();
        for (const doc of previous) {
            for (const item of doc.items) {
                const key = String(item.variantId);
                alreadyReturned.set(key, (alreadyReturned.get(key) ?? 0) + item.qty);
            }
        }
    }

    const needsRate = input.outcome !== 'replacement';
    const items = returned.found.map((entry, index) => {
        const billLine = bill?.items.find((item) => String(item.variantId) === String(entry.variant._id));
        if (bill) {
            if (!billLine) {
                errors[`items.${index}`] = 'This item was not on that bill';
                return null;
            }
            const left = billLine.qty - (alreadyReturned.get(String(entry.variant._id)) ?? 0);
            if (entry.line.qty > left) {
                errors[`items.${index}`] = `Only ${left} left to return on that bill`;
                return null;
            }
        }
        const ratePaise = entry.line.rate !== undefined ? toPaise(entry.line.rate) : (billLine?.ratePaise ?? null);
        if (needsRate && ratePaise === null) {
            errors[`items.${index}`] = 'Enter the rate for this item';
            return null;
        }
        return {
            ...lineFields(entry),
            ratePaise,
            amountPaise: ratePaise === null ? null : ratePaise * entry.line.qty
        };
    });
    if (Object.keys(errors).length > 0) return fail(422, 'Please check the highlighted items.', errors);

    const totalPaise = needsRate ? items.reduce((sum, item) => sum + item.amountPaise, 0) : 0;
    const replacementItems = replacement.found.map(lineFields);

    try {
        const outcome = await inTransaction(async (session) => {
            const fy = financialYear();
            const returnNo = formatNumber('RT', fy, await nextSeq(session, `return:${fy}`));

            const [doc] = await SalesReturn.create(
                [
                    {
                        returnNo,
                        dealerId: dealer._id,
                        dealer: { name: dealer.name, phone: dealer.phone, dealerType: dealer.dealerType },
                        billId: bill?._id ?? null,
                        billNo: bill?.billNo,
                        outcome: input.outcome,
                        restock: input.restock,
                        items,
                        replacementItems,
                        totalPaise,
                        reason: input.reason,
                        createdBy: user._id
                    }
                ],
                { session }
            );

            const warnings = [];

            if (input.restock) {
                for (const item of items) {
                    const moved = await moveStock(session, {
                        productId: item.productId,
                        variantId: item.variantId,
                        qty: item.qty,
                        type: 'return',
                        userId: user._id,
                        reference: returnNo,
                        note: input.reason
                    });
                    if (!moved) throw new BillRuleError('An item on this return no longer exists.', 422);
                }
            }

            for (const item of replacementItems) {
                const moved = await moveStock(session, {
                    productId: item.productId,
                    variantId: item.variantId,
                    qty: -item.qty,
                    type: 'replacement',
                    userId: user._id,
                    reference: returnNo,
                    note: input.reason
                });
                if (!moved) throw new BillRuleError('A replacement item no longer exists.', 422);
                if (moved.balanceAfter < 0) {
                    warnings.push({ productId: String(item.productId), variantId: String(item.variantId), name: item.name, stockQty: moved.balanceAfter });
                }
            }

            let balanceAfter = dealer.balancePaise ?? 0;
            if (input.outcome === 'credit' && totalPaise > 0) {
                const after = await Dealer.findOneAndUpdate(
                    { _id: dealer._id },
                    { $inc: { balancePaise: -totalPaise } },
                    { returnDocument: 'after', session }
                ).lean();
                balanceAfter = after.balancePaise;
                await DealerLedger.create(
                    [
                        {
                            dealerId: dealer._id,
                            type: 'return_credit',
                            amountPaise: -totalPaise,
                            balanceAfterPaise: after.balancePaise,
                            note: `${returnNo}: ${input.reason}`,
                            billId: bill?._id ?? null,
                            returnId: doc._id,
                            createdBy: user._id
                        }
                    ],
                    { session }
                );
            }

            return { returnId: doc._id, balanceAfter, warnings };
        });

        const doc = await SalesReturn.findById(outcome.returnId).lean();
        return {
            data: {
                return: serializeReturn(doc),
                dealerBalance: fromPaise(outcome.balanceAfter),
                warnings: outcome.warnings
            }
        };
    } catch (error) {
        if (error instanceof BillRuleError) return fail(error.status, error.message);
        throw error;
    }
}

export async function getReturn(id) {
    const doc = await SalesReturn.findById(id).lean();
    if (!doc) return fail(404, 'Return not found.');
    return { data: { return: serializeReturn(doc) } };
}

export async function listReturns(query) {
    const filter = {};
    if (query.dealerId) filter.dealerId = query.dealerId;

    const [items, total] = await Promise.all([
        SalesReturn.find(filter)
            .sort({ createdAt: -1, _id: -1 })
            .skip((query.page - 1) * query.limit)
            .limit(query.limit)
            .lean(),
        SalesReturn.countDocuments(filter)
    ]);

    return { data: { items: items.map(serializeReturn), page: query.page, limit: query.limit, total } };
}