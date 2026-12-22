import { Roles } from '../../common/permissions.js';
import { fromPaise } from '../products/products.utils.js';

export function viewerOf(user) {
    return { isAdmin: user.role === Roles.ADMIN };
}

function serializeItem(item, viewer) {
    const out = {
        id: String(item._id),
        productId: String(item.productId),
        variantId: String(item.variantId),
        name: item.name,
        code: item.code ?? null,
        variantLabel: item.variantLabel ?? null,
        unit: item.unit ?? 'pcs',
        qty: item.qty,
        rate: fromPaise(item.ratePaise),
        amount: fromPaise(item.amountPaise)
    };
    if (viewer.isAdmin) out.costRate = fromPaise(item.costPaise);
    return out;
}

export function serializeBill(bill, viewer) {
    return {
        id: String(bill._id),
        number: bill.billNo ?? bill.draftNo ?? null,
        billNo: bill.billNo ?? null,
        draftNo: bill.draftNo ?? null,
        status: bill.status,
        billType: bill.billType,
        fy: bill.fy,
        dealerId: String(bill.dealerId),
        dealer: {
            name: bill.dealer?.name ?? null,
            phone: bill.dealer?.phone ?? null,
            dealerType: bill.dealer?.dealerType ?? null,
            gstin: bill.dealer?.gstin ?? null,
            address: bill.dealer?.address ?? null,
            city: bill.dealer?.city ?? null
        },
        items: bill.items.map((item) => serializeItem(item, viewer)),
        total: fromPaise(bill.totalPaise),
        note: bill.note ?? null,
        createdBy: String(bill.createdBy),
        createdByRole: bill.createdByRole ?? null,
        createdAt: bill.createdAt,
        finalizedAt: bill.finalizedAt ?? null,
        cancelledAt: bill.cancelledAt ?? null,
        cancelReason: bill.cancelReason ?? null
    };
}

export function serializeSummary(bill) {
    return {
        id: String(bill._id),
        number: bill.billNo ?? bill.draftNo ?? null,
        status: bill.status,
        billType: bill.billType,
        dealerId: String(bill.dealerId),
        dealerName: bill.dealer?.name ?? null,
        itemCount: bill.items.length,
        total: fromPaise(bill.totalPaise),
        createdBy: String(bill.createdBy),
        createdAt: bill.createdAt,
        finalizedAt: bill.finalizedAt ?? null
    };
}