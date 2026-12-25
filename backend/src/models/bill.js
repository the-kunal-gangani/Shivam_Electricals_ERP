import mongoose from 'mongoose';

const { Schema } = mongoose;

const wholePaise = {
    type: Number,
    default: null,
    min: 0,
    validate: {
        validator: (value) => value === null || Number.isInteger(value),
        message: 'Amount must be a whole number of paise.'
    }
};

const itemSchema = new Schema({
    productId: { type: Schema.Types.ObjectId, ref: 'Product', required: true },
    variantId: { type: Schema.Types.ObjectId, required: true },
    name: { type: String, required: true },
    code: { type: String },
    variantLabel: { type: String },
    unit: { type: String, default: 'pcs' },
    qty: {
        type: Number,
        required: true,
        min: 1,
        validate: { validator: Number.isInteger, message: 'Quantity must be a whole number.' }
    },
    ratePaise: wholePaise,
    amountPaise: wholePaise,
    costPaise: wholePaise
});

const dealerSnapshotSchema = new Schema(
    {
        name: { type: String, required: true },
        phone: { type: String },
        dealerType: { type: String },
        gstin: { type: String },
        address: { type: String },
        city: { type: String }
    },
    { _id: false }
);

const billSchema = new Schema(
    {
        billNo: { type: String, unique: true, sparse: true },
        draftNo: { type: String, unique: true, sparse: true },
        status: { type: String, enum: ['draft', 'final', 'cancelled'], required: true },
        billType: { type: String, enum: ['wholesale', 'retail'], required: true },
        fy: { type: String, required: true },
        dealerId: { type: Schema.Types.ObjectId, ref: 'Dealer', required: true },
        dealer: { type: dealerSnapshotSchema, required: true },
        items: {
            type: [itemSchema],
            validate: { validator: (value) => value.length > 0, message: 'A bill needs at least one item.' }
        },
        totalPaise: wholePaise,
        note: { type: String, trim: true },
        createdBy: { type: Schema.Types.ObjectId, ref: 'User', required: true },
        createdByRole: { type: String },
        finalizedBy: { type: Schema.Types.ObjectId, ref: 'User' },
        finalizedAt: { type: Date },
        cancelledBy: { type: Schema.Types.ObjectId, ref: 'User' },
        cancelledAt: { type: Date },
        cancelReason: { type: String, trim: true }
    },
    { timestamps: true }
);

billSchema.index({ status: 1, createdAt: -1 });
billSchema.index({ status: 1, finalizedAt: -1 });
billSchema.index({ dealerId: 1, createdAt: -1 });
billSchema.index({ createdBy: 1, createdAt: -1 });
billSchema.index({ finalizedAt: -1 });

export const Bill = mongoose.models.Bill || mongoose.model('Bill', billSchema);