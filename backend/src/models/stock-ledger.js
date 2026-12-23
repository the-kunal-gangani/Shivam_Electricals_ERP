import mongoose from 'mongoose';

const { Schema } = mongoose;

export const STOCK_TYPES = ['opening', 'purchase', 'adjustment', 'sale', 'sale_cancel', 'return', 'replacement'];

const stockLedgerSchema = new Schema(
    {
        productId: { type: Schema.Types.ObjectId, ref: 'Product', required: true },
        variantId: { type: Schema.Types.ObjectId, required: true },
        type: { type: String, enum: STOCK_TYPES, required: true },
        qty: {
            type: Number,
            required: true,
            validate: { validator: Number.isInteger, message: 'Quantity must be a whole number of pieces.' }
        },
        balanceAfter: { type: Number, required: true },
        buyingRatePaise: { type: Number, default: null },
        supplier: { type: String, trim: true },
        reference: { type: String, trim: true },
        note: { type: String, trim: true },
        billId: { type: Schema.Types.ObjectId, ref: 'Bill', default: null },
        storeId: { type: Schema.Types.ObjectId, ref: 'Store', default: null },
        createdBy: { type: Schema.Types.ObjectId, ref: 'User', required: true }
    },
    { timestamps: { createdAt: true, updatedAt: false } }
);

stockLedgerSchema.index({ variantId: 1, createdAt: -1 });
stockLedgerSchema.index({ productId: 1, createdAt: -1 });
stockLedgerSchema.index(
    { variantId: 1, type: 1 },
    { unique: true, partialFilterExpression: { type: 'opening' } }
);

export const StockLedger =
    mongoose.models.StockLedger || mongoose.model('StockLedger', stockLedgerSchema);