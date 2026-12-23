import mongoose from 'mongoose';
import { Roles } from '../../common/permissions.js';
import { nextSeq } from '../../common/sequence.js';
import { Dealer } from '../../models/dealer.js';
import { DealerLedger } from '../../models/dealer-ledger.js';
import { Payment } from '../../models/payment.js';
import { BillRuleError, fail, financialYear, formatNumber, istDayRange } from '../bills/bills.utils.js';
import { fromPaise, toPaise } from '../products/products.utils.js';
import { serializePayment } from './payments.serializer.js';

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

function todayInIndia() {
    return new Date(Date.now() + 5.5 * 60 * 60 * 1000).toISOString().slice(0, 10);
}

export async function recordPayment(user, input) {
    const isOwner = user.role === Roles.ADMIN;

    if (!isOwner && (input.discount > 0 || input.receivedOn)) {
        return fail(403, 'Only the owner can give a discount or back-date a payment.');
    }
    if (input.receivedOn && input.receivedOn > todayInIndia()) {
        return fail(422, 'Please check the highlighted fields.', { receivedOn: 'Date cannot be in the future' });
    }

    const dealer = await Dealer.findOne({ _id: input.dealerId, isActive: true }).lean();
    if (!dealer) return fail(404, 'Dealer not found.');

    const amountPaise = toPaise(input.amount);
    const discountPaise = toPaise(input.discount);
    const receivedAt = input.receivedOn ? new Date(`${input.receivedOn}T12:00:00+05:30`) : new Date();

    try {
        const outcome = await inTransaction(async (session) => {
            const fy = financialYear();
            const receiptNo = formatNumber('RC', fy, await nextSeq(session, `receipt:${fy}`));

            const after = await Dealer.findOneAndUpdate(
                { _id: dealer._id },
                { $inc: { balancePaise: -(amountPaise + discountPaise) } },
                { returnDocument: 'after', session }
            ).lean();

            const afterPayment = after.balancePaise + discountPaise;
            if (discountPaise > Math.max(0, afterPayment)) {
                throw new BillRuleError('Discount cannot be more than what the dealer still owes.', 422);
            }

            const [payment] = await Payment.create(
                [
                    {
                        receiptNo,
                        dealerId: dealer._id,
                        dealer: { name: dealer.name, phone: dealer.phone, dealerType: dealer.dealerType },
                        amountPaise,
                        discountPaise,
                        mode: input.mode,
                        reference: input.reference,
                        note: input.note,
                        receivedAt,
                        balanceAfterPaise: after.balancePaise,
                        createdBy: user._id,
                        createdByRole: user.role
                    }
                ],
                { session }
            );

            const entries = [
                {
                    dealerId: dealer._id,
                    type: 'payment',
                    amountPaise: -amountPaise,
                    balanceAfterPaise: afterPayment,
                    note: `${receiptNo} (${input.mode})`,
                    paymentId: payment._id,
                    createdBy: user._id
                }
            ];
            if (discountPaise > 0) {
                entries.push({
                    dealerId: dealer._id,
                    type: 'discount',
                    amountPaise: -discountPaise,
                    balanceAfterPaise: after.balancePaise,
                    note: `${receiptNo} discount`,
                    paymentId: payment._id,
                    createdBy: user._id
                });
            }
            await DealerLedger.create(entries, { session, ordered: true });

            return { paymentId: payment._id, balanceAfter: after.balancePaise };
        });

        const payment = await Payment.findById(outcome.paymentId).lean();
        return {
            data: {
                payment: serializePayment(payment),
                dealerBalance: fromPaise(outcome.balanceAfter),
                overpaid: outcome.balanceAfter < 0
            }
        };
    } catch (error) {
        if (error instanceof BillRuleError) return fail(error.status, error.message);
        throw error;
    }
}

export async function voidPayment(user, id, reason) {
    try {
        const outcome = await inTransaction(async (session) => {
            const payment = await Payment.findOneAndUpdate(
                { _id: id, status: 'active' },
                { $set: { status: 'void', voidedBy: user._id, voidedAt: new Date(), voidReason: reason } },
                { returnDocument: 'after', session }
            ).lean();
            if (!payment) return null;

            const total = payment.amountPaise + (payment.discountPaise ?? 0);
            const after = await Dealer.findOneAndUpdate(
                { _id: payment.dealerId },
                { $inc: { balancePaise: total } },
                { returnDocument: 'after', session }
            ).lean();

            const entries = [
                {
                    dealerId: payment.dealerId,
                    type: 'payment_void',
                    amountPaise: payment.amountPaise,
                    balanceAfterPaise: after.balancePaise - (payment.discountPaise ?? 0),
                    note: `${payment.receiptNo} voided: ${reason}`,
                    paymentId: payment._id,
                    createdBy: user._id
                }
            ];
            if ((payment.discountPaise ?? 0) > 0) {
                entries.push({
                    dealerId: payment.dealerId,
                    type: 'discount_void',
                    amountPaise: payment.discountPaise,
                    balanceAfterPaise: after.balancePaise,
                    note: `${payment.receiptNo} discount voided`,
                    paymentId: payment._id,
                    createdBy: user._id
                });
            }
            await DealerLedger.create(entries, { session, ordered: true });

            return { paymentId: payment._id, balanceAfter: after.balancePaise };
        });

        if (!outcome) return fail(409, 'Only an active payment can be voided.');

        const payment = await Payment.findById(outcome.paymentId).lean();
        return { data: { payment: serializePayment(payment), dealerBalance: fromPaise(outcome.balanceAfter) } };
    } catch (error) {
        if (error instanceof BillRuleError) return fail(error.status, error.message);
        throw error;
    }
}

export async function getPayment(user, id) {
    const filter = user.role === Roles.ADMIN ? { _id: id } : { _id: id, createdBy: user._id };
    const payment = await Payment.findOne(filter).lean();
    if (!payment) return fail(404, 'Payment not found.');
    return { data: { payment: serializePayment(payment) } };
}

export async function listPayments(user, query) {
    const filter = {};
    if (user.role !== Roles.ADMIN) filter.createdBy = user._id;
    if (query.dealerId) filter.dealerId = query.dealerId;
    if (query.status) filter.status = query.status;
    if (query.from || query.to) filter.receivedAt = istDayRange(query.from, query.to);

    const [items, total] = await Promise.all([
        Payment.find(filter)
            .sort({ receivedAt: -1, _id: -1 })
            .skip((query.page - 1) * query.limit)
            .limit(query.limit)
            .lean(),
        Payment.countDocuments(filter)
    ]);

    return { data: { items: items.map(serializePayment), page: query.page, limit: query.limit, total } };
}