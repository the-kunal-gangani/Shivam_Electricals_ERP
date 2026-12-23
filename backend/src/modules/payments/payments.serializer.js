import { fromPaise } from '../products/products.utils.js';

export function serializePayment(payment) {
    return {
        id: String(payment._id),
        receiptNo: payment.receiptNo,
        dealerId: String(payment.dealerId),
        dealer: {
            name: payment.dealer?.name ?? null,
            phone: payment.dealer?.phone ?? null,
            dealerType: payment.dealer?.dealerType ?? null
        },
        amount: fromPaise(payment.amountPaise),
        discount: fromPaise(payment.discountPaise ?? 0),
        totalCredited: fromPaise(payment.amountPaise + (payment.discountPaise ?? 0)),
        mode: payment.mode,
        reference: payment.reference ?? null,
        note: payment.note ?? null,
        receivedAt: payment.receivedAt,
        status: payment.status,
        balanceAfter: fromPaise(payment.balanceAfterPaise),
        createdBy: String(payment.createdBy),
        createdAt: payment.createdAt,
        voidedAt: payment.voidedAt ?? null,
        voidReason: payment.voidReason ?? null
    };
}