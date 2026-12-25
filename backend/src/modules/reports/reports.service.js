import { DEFAULT_CREDIT_LIMIT_PAISE, DealerTypeInfo } from '../../common/business-rules.js';
import { Bill } from '../../models/bill.js';
import { Dealer } from '../../models/dealer.js';
import { Payment } from '../../models/payment.js';
import { Product } from '../../models/product.js';
import { SalesReturn } from '../../models/sales-return.js';
import { fromPaise } from '../products/products.utils.js';
import { lowStockPipeline } from '../stock/stock.service.js';
import { fail } from '../bills/bills.utils.js';
import { istText, listDays, monthStart, percent, resolveRange, todayIst, toCsv } from './reports.utils.js';

const MAX_EXPORT_ROWS = 20000;

export function salesMatch(range, extra = {}) {
    return { status: 'final', finalizedAt: range, ...extra };
}

export async function salesByType(range) {
    const rows = await Bill.aggregate([
        { $match: salesMatch(range) },
        { $group: { _id: '$billType', count: { $sum: 1 }, total: { $sum: '$totalPaise' } } }
    ]);
    const pick = (type) => rows.find((row) => row._id === type) ?? { count: 0, total: 0 };
    const wholesale = pick('wholesale');
    const retail = pick('retail');
    const count = wholesale.count + retail.count;
    const total = wholesale.total + retail.total;
    return {
        total: fromPaise(total),
        count,
        averageBill: count ? fromPaise(Math.round(total / count)) : 0,
        wholesale: { count: wholesale.count, total: fromPaise(wholesale.total) },
        retail: { count: retail.count, total: fromPaise(retail.total) },
        rawTotalPaise: total
    };
}

export async function profitFigures(range) {
    const [row] = await Bill.aggregate([
        { $match: salesMatch(range) },
        { $unwind: '$items' },
        {
            $group: {
                _id: null,
                revenue: { $sum: { $ifNull: ['$items.amountPaise', 0] } },
                revenueWithCost: {
                    $sum: {
                        $cond: [{ $ne: [{ $ifNull: ['$items.costPaise', null] }, null] }, { $ifNull: ['$items.amountPaise', 0] }, 0]
                    }
                },
                cost: {
                    $sum: {
                        $cond: [
                            { $ne: [{ $ifNull: ['$items.costPaise', null] }, null] },
                            { $multiply: ['$items.qty', '$items.costPaise'] },
                            0
                        ]
                    }
                }
            }
        }
    ]);
    const revenue = row?.revenue ?? 0;
    const revenueWithCost = row?.revenueWithCost ?? 0;
    const cost = row?.cost ?? 0;
    return {
        revenue: fromPaise(revenue),
        revenueWithCost: fromPaise(revenueWithCost),
        cost: fromPaise(cost),
        profit: fromPaise(revenueWithCost - cost),
        coveragePercent: percent(revenueWithCost, revenue)
    };
}

export async function collectionFigures(range) {
    const [row] = await Payment.aggregate([
        { $match: { status: 'active', receivedAt: range } },
        { $group: { _id: null, received: { $sum: '$amountPaise' }, discount: { $sum: '$discountPaise' }, count: { $sum: 1 } } }
    ]);
    return {
        received: fromPaise(row?.received ?? 0),
        discountGiven: fromPaise(row?.discount ?? 0),
        count: row?.count ?? 0
    };
}

export async function returnFigures(range) {
    const rows = await SalesReturn.aggregate([
        { $match: { createdAt: range } },
        { $group: { _id: '$outcome', total: { $sum: '$totalPaise' }, count: { $sum: 1 } } }
    ]);
    const pick = (outcome) => rows.find((row) => row._id === outcome) ?? { total: 0, count: 0 };
    return {
        creditTotal: fromPaise(pick('credit').total),
        refundTotal: fromPaise(pick('refund').total),
        replacements: pick('replacement').count,
        creditPaise: pick('credit').total,
        refundPaise: pick('refund').total
    };
}

export async function outstandingFigures() {
    const [row] = await Dealer.aggregate([
        { $match: { isActive: true } },
        {
            $group: {
                _id: null,
                receivable: { $sum: { $cond: [{ $gt: ['$balancePaise', 0] }, '$balancePaise', 0] } },
                advances: { $sum: { $cond: [{ $lt: ['$balancePaise', 0] }, { $abs: '$balancePaise' }, 0] } },
                dealersOwing: { $sum: { $cond: [{ $gt: ['$balancePaise', 0] }, 1, 0] } },
                overLimit: {
                    $sum: {
                        $cond: [{ $gt: ['$balancePaise', { $ifNull: ['$creditLimitPaise', DEFAULT_CREDIT_LIMIT_PAISE] }] }, 1, 0]
                    }
                }
            }
        }
    ]);
    return {
        receivable: fromPaise(row?.receivable ?? 0),
        advances: fromPaise(row?.advances ?? 0),
        dealersOwing: row?.dealersOwing ?? 0,
        overLimitDealers: row?.overLimit ?? 0
    };
}

export async function stockFigures() {
    const [row] = await Product.aggregate([
        { $match: { isActive: true } },
        { $unwind: '$variants' },
        { $match: { 'variants.isActive': { $ne: false } } },
        {
            $group: {
                _id: null,
                items: { $sum: 1 },
                pieces: { $sum: { $max: [{ $ifNull: ['$variants.stockQty', 0] }, 0] } },
                outOfStock: { $sum: { $cond: [{ $lte: [{ $ifNull: ['$variants.stockQty', 0] }, 0] }, 1, 0] } },
                negative: { $sum: { $cond: [{ $lt: [{ $ifNull: ['$variants.stockQty', 0] }, 0] }, 1, 0] } },
                valueAtCost: {
                    $sum: {
                        $cond: [
                            { $ne: [{ $ifNull: ['$variants.costPaise', null] }, null] },
                            { $multiply: [{ $max: [{ $ifNull: ['$variants.stockQty', 0] }, 0] }, '$variants.costPaise'] },
                            0
                        ]
                    }
                },
                itemsValued: {
                    $sum: { $cond: [{ $ne: [{ $ifNull: ['$variants.costPaise', null] }, null] }, 1, 0] }
                }
            }
        }
    ]);
    const [low] = await Product.aggregate([...lowStockPipeline(), { $count: 'total' }]);
    return {
        items: row?.items ?? 0,
        pieces: row?.pieces ?? 0,
        outOfStock: row?.outOfStock ?? 0,
        negative: row?.negative ?? 0,
        valueAtCost: fromPaise(row?.valueAtCost ?? 0),
        itemsValued: row?.itemsValued ?? 0,
        lowStockItems: low?.total ?? 0
    };
}

export async function summary(query) {
    const { from, to, range } = resolveRange(query.from, query.to);
    const [sales, returns, collections, profit, outstanding, stock] = await Promise.all([
        salesByType(range),
        returnFigures(range),
        collectionFigures(range),
        profitFigures(range),
        outstandingFigures(),
        stockFigures()
    ]);

    const { rawTotalPaise, ...salesOut } = sales;
    const { creditPaise, refundPaise, ...returnsOut } = returns;

    return {
        data: {
            range: { from, to },
            sales: salesOut,
            returns: returnsOut,
            netSales: fromPaise(rawTotalPaise - creditPaise - refundPaise),
            collections,
            profit,
            outstanding,
            stock
        }
    };
}

export async function dailySales(query) {
    const { from, to, range } = resolveRange(query.from, query.to, 30);
    const rows = await Bill.aggregate([
        { $match: salesMatch(range) },
        {
            $group: {
                _id: { $dateToString: { format: '%Y-%m-%d', date: '$finalizedAt', timezone: '+05:30' } },
                bills: { $sum: 1 },
                total: { $sum: '$totalPaise' },
                wholesale: { $sum: { $cond: [{ $eq: ['$billType', 'wholesale'] }, '$totalPaise', 0] } },
                retail: { $sum: { $cond: [{ $eq: ['$billType', 'retail'] }, '$totalPaise', 0] } }
            }
        }
    ]);
    const byDay = new Map(rows.map((row) => [row._id, row]));
    const days = listDays(from, to).map((date) => {
        const row = byDay.get(date);
        return {
            date,
            bills: row?.bills ?? 0,
            total: fromPaise(row?.total ?? 0),
            wholesale: fromPaise(row?.wholesale ?? 0),
            retail: fromPaise(row?.retail ?? 0)
        };
    });
    return { data: { range: { from, to }, days } };
}

export async function topDealers(query) {
    const { from, to, range } = resolveRange(query.from, query.to, 30);
    const rows = await Bill.aggregate([
        { $match: salesMatch(range) },
        { $group: { _id: '$dealerId', name: { $first: '$dealer.name' }, bills: { $sum: 1 }, total: { $sum: '$totalPaise' } } },
        { $sort: { total: -1, _id: 1 } },
        { $limit: query.limit },
        { $lookup: { from: 'dealers', localField: '_id', foreignField: '_id', as: 'dealerDoc' } },
        { $project: { name: 1, bills: 1, total: 1, balance: { $arrayElemAt: ['$dealerDoc.balancePaise', 0] } } }
    ]);
    return {
        data: {
            range: { from, to },
            items: rows.map((row) => ({
                dealerId: String(row._id),
                name: row.name,
                bills: row.bills,
                total: fromPaise(row.total),
                outstanding: fromPaise(row.balance ?? 0)
            }))
        }
    };
}

export async function staffSales(query) {
    const { from, to, range } = resolveRange(query.from, query.to, 30);
    const rows = await Bill.aggregate([
        { $match: salesMatch(range) },
        {
            $group: {
                _id: '$createdBy',
                role: { $first: '$createdByRole' },
                bills: { $sum: 1 },
                total: { $sum: '$totalPaise' }
            }
        },
        { $sort: { total: -1, _id: 1 } },
        { $lookup: { from: 'users', localField: '_id', foreignField: '_id', as: 'userDoc' } },
        { $project: { role: 1, bills: 1, total: 1, name: { $arrayElemAt: ['$userDoc.name', 0] } } }
    ]);
    return {
        data: {
            range: { from, to },
            items: rows.map((row) => ({
                userId: String(row._id),
                name: row.name ?? 'Unknown',
                role: row.role ?? null,
                bills: row.bills,
                total: fromPaise(row.total)
            }))
        }
    };
}

export async function outstandingList(query) {
    const filter = { isActive: true, balancePaise: { $gt: 0 } };
    const [dealers, total] = await Promise.all([
        Dealer.find(filter)
            .sort({ balancePaise: -1, _id: 1 })
            .skip((query.page - 1) * query.limit)
            .limit(query.limit)
            .lean(),
        Dealer.countDocuments(filter)
    ]);
    const items = dealers.map((dealer) => {
        const limit = dealer.creditLimitPaise ?? DEFAULT_CREDIT_LIMIT_PAISE;
        return {
            dealerId: String(dealer._id),
            name: dealer.name,
            phone: dealer.phone ?? null,
            dealerType: dealer.dealerType,
            dealerTypeLabel: DealerTypeInfo[dealer.dealerType]?.label ?? dealer.dealerType,
            balance: fromPaise(dealer.balancePaise),
            creditLimit: fromPaise(limit),
            overLimit: dealer.balancePaise > limit
        };
    });
    return { data: { items, page: query.page, limit: query.limit, total } };
}

export async function mySummary(user) {
    const today = todayIst();
    const dayRange = resolveRange(today, today).range;
    const monthRange = resolveRange(monthStart(today), today).range;

    const totals = async (range) => {
        const [row] = await Bill.aggregate([
            { $match: salesMatch(range, { createdBy: user._id }) },
            { $group: { _id: null, bills: { $sum: 1 }, total: { $sum: '$totalPaise' } } }
        ]);
        return { bills: row?.bills ?? 0, total: fromPaise(row?.total ?? 0) };
    };

    const [todayTotals, monthTotals, drafts, low] = await Promise.all([
        totals(dayRange),
        totals(monthRange),
        Bill.countDocuments({ status: 'draft', createdBy: user._id }),
        Product.aggregate([...lowStockPipeline(), { $count: 'total' }])
    ]);

    return {
        data: { today: todayTotals, month: monthTotals, draftsPending: drafts, lowStockItems: low[0]?.total ?? 0 }
    };
}

async function exportRows(model, filter, sort, select) {
    const count = await model.countDocuments(filter);
    if (count > MAX_EXPORT_ROWS) return { tooMany: count };
    const query = model.find(filter).sort(sort);
    if (select) query.select(select);
    return { rows: await query.lean() };
}

export async function exportBills(query) {
    const { from, to, range } = resolveRange(query.from, query.to, 30);
    const result = await exportRows(Bill, salesMatch(range), { finalizedAt: 1, _id: 1 }, null);
    if (result.tooMany) return fail(422, `Too many bills (${result.tooMany}). Choose a shorter date range.`);

    const lines = result.rows.flatMap((bill) => bill.items.map((item) => ({ bill, item })));
    const columns = [
        { label: 'Date', value: ({ bill }) => istText(bill.finalizedAt) },
        { label: 'Bill No', value: ({ bill }) => bill.billNo },
        { label: 'Type', value: ({ bill }) => bill.billType },
        { label: 'Dealer', value: ({ bill }) => bill.dealer?.name },
        { label: 'Item', value: ({ item }) => item.name },
        { label: 'Code', value: ({ item }) => item.code },
        { label: 'Variant', value: ({ item }) => item.variantLabel },
        { label: 'Qty', value: ({ item }) => item.qty },
        { label: 'Rate', value: ({ item }) => fromPaise(item.ratePaise) },
        { label: 'Amount', value: ({ item }) => fromPaise(item.amountPaise) },
        { label: 'Cost rate', value: ({ item }) => fromPaise(item.costPaise) },
        { label: 'Bill total', value: ({ bill }) => fromPaise(bill.totalPaise) }
    ];
    return { data: { filename: `bills_${from}_to_${to}.csv`, csv: toCsv(columns, lines) } };
}

export async function exportPayments(query) {
    const { from, to, range } = resolveRange(query.from, query.to, 30);
    const result = await exportRows(Payment, { receivedAt: range }, { receivedAt: 1, _id: 1 }, null);
    if (result.tooMany) return fail(422, `Too many payments (${result.tooMany}). Choose a shorter date range.`);

    const columns = [
        { label: 'Date', value: (row) => istText(row.receivedAt) },
        { label: 'Receipt No', value: (row) => row.receiptNo },
        { label: 'Dealer', value: (row) => row.dealer?.name },
        { label: 'Amount', value: (row) => fromPaise(row.amountPaise) },
        { label: 'Discount', value: (row) => fromPaise(row.discountPaise ?? 0) },
        { label: 'Mode', value: (row) => row.mode },
        { label: 'Reference', value: (row) => row.reference },
        { label: 'Status', value: (row) => row.status }
    ];
    return { data: { filename: `payments_${from}_to_${to}.csv`, csv: toCsv(columns, result.rows) } };
}

export async function exportOutstanding() {
    const dealers = await Dealer.find({ isActive: true, balancePaise: { $ne: 0 } })
        .sort({ balancePaise: -1, _id: 1 })
        .lean();
    const columns = [
        { label: 'Dealer', value: (row) => row.name },
        { label: 'Phone', value: (row) => row.phone },
        { label: 'Type', value: (row) => DealerTypeInfo[row.dealerType]?.label ?? row.dealerType },
        { label: 'Balance', value: (row) => fromPaise(row.balancePaise) },
        { label: 'Credit limit', value: (row) => fromPaise(row.creditLimitPaise ?? DEFAULT_CREDIT_LIMIT_PAISE) },
        { label: 'Over limit', value: (row) => ((row.balancePaise > (row.creditLimitPaise ?? DEFAULT_CREDIT_LIMIT_PAISE)) ? 'Yes' : 'No') }
    ];
    return { data: { filename: `outstanding_${todayIst()}.csv`, csv: toCsv(columns, dealers) } };
}

export async function exportStock() {
    const products = await Product.find({ isActive: true }).sort({ brand: 1, name: 1, _id: 1 }).lean();
    const lines = products.flatMap((product) =>
        product.variants.filter((variant) => variant.isActive !== false).map((variant) => ({ product, variant }))
    );
    if (lines.length > MAX_EXPORT_ROWS) return fail(422, `Too many items (${lines.length}) to export at once.`);

    const columns = [
        { label: 'Brand', value: ({ product }) => product.brand },
        { label: 'Item', value: ({ product }) => product.name },
        { label: 'Code', value: ({ product }) => product.code },
        { label: 'Variant', value: ({ variant }) => variant.label },
        { label: 'Stock (pcs)', value: ({ variant }) => variant.stockQty ?? 0 },
        { label: 'Reorder level', value: ({ variant }) => variant.reorderLevel ?? 0 },
        { label: 'Wholesale rate', value: ({ variant }) => fromPaise(variant.wholesalePaise) },
        { label: 'Retail rate', value: ({ variant }) => fromPaise(variant.retailPaise) },
        { label: 'Buying rate', value: ({ variant }) => fromPaise(variant.costPaise) }
    ];
    return { data: { filename: `stock_${todayIst()}.csv`, csv: toCsv(columns, lines) } };
}