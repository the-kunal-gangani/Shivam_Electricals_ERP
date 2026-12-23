import { fromPaise } from '../products/products.utils.js';

export function serializeReturn(doc) {
    return {
        id: String(doc._id),
        returnNo: doc.returnNo,
        dealerId: String(doc.dealerId),
        dealer: {
            name: doc.dealer?.name ?? null,
            phone: doc.dealer?.phone ?? null,
            dealerType: doc.dealer?.dealerType ?? null
        },
        billId: doc.billId ? String(doc.billId) : null,
        billNo: doc.billNo ?? null,
        outcome: doc.outcome,
        restock: doc.restock,
        items: doc.items.map((item) => ({
            id: String(item._id),
            productId: String(item.productId),
            variantId: String(item.variantId),
            name: item.name,
            code: item.code ?? null,
            variantLabel: item.variantLabel ?? null,
            qty: item.qty,
            rate: fromPaise(item.ratePaise),
            amount: fromPaise(item.amountPaise)
        })),
        replacementItems: (doc.replacementItems ?? []).map((item) => ({
            id: String(item._id),
            productId: String(item.productId),
            variantId: String(item.variantId),
            name: item.name,
            code: item.code ?? null,
            variantLabel: item.variantLabel ?? null,
            qty: item.qty
        })),
        total: fromPaise(doc.totalPaise),
        reason: doc.reason,
        createdBy: String(doc.createdBy),
        createdAt: doc.createdAt
    };
}