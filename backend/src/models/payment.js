import mongoose from 'mongoose';

const { Schema } = mongoose;

const wholePaise = (min) => ({
    type: Number,
    required: true,
    min,
    validate: { validator: Number.isInteger, message: 'Amount must be a whole number of paise.' }
});

const paymentSchema = new Schema(
    {
        receiptNo: { type: String, required: true, unique: true },
        dealerId: { type: Schema.Types.ObjectId, ref: 'Dealer', required: true },
        dealer: {
            type: new Schema(
                { name: { type: String, required: true }, phone: { type: String }, dealerType: { type: String } },
                { _id: false }
            ),
            required: true
        },
        amountPaise: wholePaise(1),
        discountPaise: { ...wholePaise(0), default: 0 },
        mode: { type: String, enum: ['cash', 'upi', 'bank', 'cheque', 'other'], required: true },
        reference: { type: String, trim: true },
        note: { type: String, trim: true },
        receivedAt: { type: Date, required: true },
        status: { type: String, enum: ['active', 'void'], default: 'active' },
        balanceAfterPaise: { type: Number, required: true },
        createdBy: { type: Schema.Types.ObjectId, ref: 'User', required: true },
        createdByRole: { type: String },
        voidedBy: { type: Schema.Types.ObjectId, ref: 'User' },
        voidedAt: { type: Date },
        voidReason: { type: String, trim: true }
    },
    { timestamps: true }
);

paymentSchema.index({ dealerId: 1, receivedAt: -1 });
paymentSchema.index({ createdBy: 1, createdAt: -1 });
paymentSchema.index({ receivedAt: -1 });

export const Payment = mongoose.models.Payment || mongoose.model('Payment', paymentSchema);