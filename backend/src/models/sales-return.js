import mongoose from 'mongoose';

const { Schema } = mongoose;

const nullablePaise = {
    type: Number,
    default: null,
    min: 0,
    validate: {
        validator: (value) => value === null || Number.isInteger(value),
        message: 'Amount must be a whole number of paise.'
    }
};

const lineFields = {
    productId: { type: Schema.Types.ObjectId, ref: 'Product', required: true },
    variantId: { type: Schema.Types.ObjectId, required: true },
    name: { type: String, required: true },
    code: { type: String },
    variantLabel: { type: String },
    qty: {
        type: Number,
        required: true,
        min: 1,
        validate: { validator: Number.isInteger, message: 'Quantity must be a whole number.' }
    }
};

const returnedItemSchema = new Schema({ ...lineFields, ratePaise: nullablePaise, amountPaise: nullablePaise });
const replacementItemSchema = new Schema({ ...lineFields });

const salesReturnSchema = new Schema(
    {
        returnNo: { type: String, required: true, unique: true },
        dealerId: { type: Schema.Types.ObjectId, ref: 'Dealer', required: true },
        dealer: {
            type: new Schema(
                { name: { type: String, required: true }, phone: { type: String }, dealerType: { type: String } },
                { _id: false }
            ),
            required: true
        },
        billId: { type: Schema.Types.ObjectId, ref: 'Bill', default: null },
        billNo: { type: String },
        outcome: { type: String, enum: ['credit', 'refund', 'replacement'], required: true },
        restock: { type: Boolean, default: true },
        items: {
            type: [returnedItemSchema],
            validate: { validator: (value) => value.length > 0, message: 'A return needs at least one item.' }
        },
        replacementItems: { type: [replacementItemSchema], default: [] },
        totalPaise: { type: Number, default: 0, min: 0 },
        reason: { type: String, required: true, trim: true },
        createdBy: { type: Schema.Types.ObjectId, ref: 'User', required: true }
    },
    { timestamps: true }
);

salesReturnSchema.index({ dealerId: 1, createdAt: -1 });
salesReturnSchema.index({ billId: 1 });

export const SalesReturn =
    mongoose.models.SalesReturn || mongoose.model('SalesReturn', salesReturnSchema);