import mongoose from 'mongoose';
import { Roles } from '../../common/permissions.js';
import { Product } from '../../models/product.js';
import { RateHistory } from '../../models/rate-history.js';
import { StockLedger } from '../../models/stock-ledger.js';
import { fromPaise, searchClauses, toPaise } from '../products/products.utils.js';
import { fail, isDuplicateKey, isLow, StockRuleError, toPieces } from './stock.utils.js';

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

export async function moveStock(
    session,
    { productId, variantId, qty, type, userId, buyingRatePaise = null, supplier, reference, note, allowNegative = true, storeId = null, billId = null }
) {
    const updated = await Product.findOneAndUpdate(
        { _id: productId, 'variants._id': variantId },
        { $inc: { 'variants.$.stockQty': qty } },
        { returnDocument: 'after', session }
    )
        .select('variants')
        .lean();

    if (!updated) return null;

    const variant = updated.variants.find((item) => String(item._id) === String(variantId));
    const balanceAfter = variant.stockQty ?? 0;

    if (!allowNegative && balanceAfter < 0) throw new StockRuleError('Stock cannot go below zero.');

    await StockLedger.create(
        [{ productId, variantId, type, qty, balanceAfter, buyingRatePaise, supplier, reference, note, storeId, billId, createdBy: userId }],
        { session }
    );

    return { balanceAfter };
}

export async function recordInward(user, input) {
    const isAdmin = user.role === Roles.ADMIN;

    if (!isAdmin && input.lines.some((line) => line.buyingRate !== undefined && line.buyingRate !== null)) {
        return fail(403, 'Only the owner can record buying rates.');
    }

    const ids = [...new Set(input.lines.map((line) => line.productId))];
    const products = await Product.find({ _id: { $in: ids } })
        .select('packSize variants._id variants.costPaise')
        .lean();
    const byId = new Map(products.map((product) => [String(product._id), product]));

    const missing = {};
    input.lines.forEach((line, index) => {
        const product = byId.get(line.productId);
        if (!product || !product.variants.some((variant) => String(variant._id) === line.variantId)) {
            missing[`lines.${index}`] = 'Product or variant not found';
        }
    });
    if (Object.keys(missing).length > 0) return fail(422, 'Some items were not found.', missing);

    const type = input.kind === 'opening' ? 'opening' : 'purchase';

    try {
        const lines = await inTransaction(async (session) => {
            const results = [];

            for (const line of input.lines) {
                const product = byId.get(line.productId);
                const variant = product.variants.find((item) => String(item._id) === line.variantId);
                const pieces = toPieces(line.qty, line.unit, product.packSize);
                const buyingRatePaise =
                    line.buyingRate === undefined || line.buyingRate === null ? null : toPaise(line.buyingRate);

                const moved = await moveStock(session, {
                    productId: line.productId,
                    variantId: line.variantId,
                    qty: pieces,
                    type,
                    userId: user._id,
                    buyingRatePaise,
                    supplier: input.supplier,
                    reference: input.reference,
                    note: input.note
                });
                if (!moved) throw new StockRuleError('Item not found.');

                if (buyingRatePaise !== null && buyingRatePaise !== (variant.costPaise ?? null)) {
                    await Product.updateOne(
                        { _id: line.productId, 'variants._id': line.variantId },
                        { $set: { 'variants.$.costPaise': buyingRatePaise } },
                        { session }
                    );
                    await RateHistory.create(
                        [
                            {
                                productId: line.productId,
                                variantId: line.variantId,
                                field: 'costRate',
                                oldPaise: variant.costPaise ?? null,
                                newPaise: buyingRatePaise,
                                changedBy: user._id,
                                source: 'stock'
                            }
                        ],
                        { session }
                    );
                }

                results.push({
                    productId: line.productId,
                    variantId: line.variantId,
                    added: pieces,
                    stockQty: moved.balanceAfter
                });
            }

            return results;
        });

        return { data: { type, lines } };
    } catch (error) {
        if (isDuplicateKey(error)) {
            return fail(409, 'Opening stock was already recorded for one or more of these items.');
        }
        if (error instanceof StockRuleError) return fail(409, error.message);
        throw error;
    }
}

export async function adjustStock(user, input) {
    const exists = await Product.exists({ _id: input.productId, 'variants._id': input.variantId });
    if (!exists) return fail(404, 'Product or variant not found.');

    try {
        const moved = await inTransaction((session) =>
            moveStock(session, {
                productId: input.productId,
                variantId: input.variantId,
                qty: input.qty,
                type: 'adjustment',
                userId: user._id,
                note: input.reason,
                allowNegative: false
            })
        );
        if (!moved) return fail(404, 'Product or variant not found.');

        return {
            data: {
                productId: input.productId,
                variantId: input.variantId,
                change: input.qty,
                stockQty: moved.balanceAfter
            }
        };
    } catch (error) {
        if (error instanceof StockRuleError) return fail(409, error.message);
        throw error;
    }
}

export async function setReorderLevel(variantId, level) {
    const updated = await Product.findOneAndUpdate(
        { 'variants._id': variantId },
        { $set: { 'variants.$.reorderLevel': level } },
        { returnDocument: 'after' }
    )
        .select('variants')
        .lean();

    if (!updated) return fail(404, 'Variant not found.');

    const variant = updated.variants.find((item) => String(item._id) === variantId);
    return {
        data: {
            variantId,
            reorderLevel: variant.reorderLevel ?? 0,
            stockQty: variant.stockQty ?? 0,
            lowStock: isLow(variant)
        }
    };
}

export async function listLedger(query) {
    const filter = {};
    if (query.productId) filter.productId = query.productId;
    if (query.variantId) filter.variantId = query.variantId;
    if (query.type) filter.type = query.type;

    const [entries, total] = await Promise.all([
        StockLedger.find(filter)
            .sort({ createdAt: -1, _id: -1 })
            .skip((query.page - 1) * query.limit)
            .limit(query.limit)
            .lean(),
        StockLedger.countDocuments(filter)
    ]);

    const productIds = [...new Set(entries.map((entry) => String(entry.productId)))];
    const products = await Product.find({ _id: { $in: productIds } })
        .select('name code brand variants._id variants.label')
        .lean();
    const byId = new Map(products.map((product) => [String(product._id), product]));

    const items = entries.map((entry) => {
        const product = byId.get(String(entry.productId));
        const variant = product?.variants.find((item) => String(item._id) === String(entry.variantId));
        return {
            id: String(entry._id),
            type: entry.type,
            qty: entry.qty,
            balanceAfter: entry.balanceAfter,
            buyingRate: fromPaise(entry.buyingRatePaise),
            supplier: entry.supplier ?? null,
            reference: entry.reference ?? null,
            note: entry.note ?? null,
            productId: String(entry.productId),
            variantId: String(entry.variantId),
            productName: product?.name ?? null,
            productCode: product?.code ?? null,
            variantLabel: variant?.label ?? null,
            createdBy: String(entry.createdBy),
            createdAt: entry.createdAt
        };
    });

    return { data: { items, page: query.page, limit: query.limit, total } };
}

export function lowStockPipeline(search) {
    const match = { isActive: true };
    const clauses = searchClauses(search);
    if (clauses.length > 0) match.$and = clauses;

    return [
        { $match: match },
        { $unwind: '$variants' },
        {
            $match: {
                'variants.isActive': true,
                $expr: {
                    $and: [
                        { $gt: ['$variants.reorderLevel', 0] },
                        { $lte: [{ $ifNull: ['$variants.stockQty', 0] }, '$variants.reorderLevel'] }
                    ]
                }
            }
        }
    ];
}

export async function listLowStock(query) {
    const base = lowStockPipeline(query.search);

    const [rows, counted] = await Promise.all([
        Product.aggregate([
            ...base,
            { $sort: { brand: 1, name: 1, _id: 1 } },
            { $skip: (query.page - 1) * query.limit },
            { $limit: query.limit },
            {
                $project: {
                    brand: 1,
                    name: 1,
                    code: 1,
                    'variants._id': 1,
                    'variants.label': 1,
                    'variants.stockQty': 1,
                    'variants.reorderLevel': 1
                }
            }
        ]),
        Product.aggregate([...base, { $count: 'total' }])
    ]);

    const items = rows.map((row) => {
        const stockQty = row.variants.stockQty ?? 0;
        return {
            productId: String(row._id),
            variantId: String(row.variants._id),
            brand: row.brand,
            name: row.name,
            code: row.code ?? null,
            label: row.variants.label,
            stockQty,
            reorderLevel: row.variants.reorderLevel,
            shortBy: row.variants.reorderLevel - stockQty
        };
    });

    return { data: { items, page: query.page, limit: query.limit, total: counted[0]?.total ?? 0 } };
}