import mongoose from 'mongoose';

const { Schema } = mongoose;

const dealerLedgerSchema = new Schema(
  {
    dealerId: { type: Schema.Types.ObjectId, ref: 'Dealer', required: true },
    type: { type: String, enum: ['opening', 'adjustment', 'bill', 'bill_cancel', 'payment', 'discount', 'payment_void', 'discount_void', 'return_credit'], required: true },
    amountPaise: {
      type: Number,
      required: true,
      validate: {
        validator: Number.isInteger,
        message: 'Amount must be a whole number of paise.'
      }
    },
    balanceAfterPaise: { type: Number, required: true },
    note: { type: String, trim: true },
    billId: { type: Schema.Types.ObjectId, ref: 'Bill', default: null },
    paymentId: { type: Schema.Types.ObjectId, ref: 'Payment', default: null },
    returnId: { type: Schema.Types.ObjectId, ref: 'SalesReturn', default: null },
    createdBy: { type: Schema.Types.ObjectId, ref: 'User', required: true }
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

dealerLedgerSchema.index({ dealerId: 1, createdAt: -1 });
dealerLedgerSchema.index(
  { dealerId: 1, type: 1 },
  { unique: true, partialFilterExpression: { type: 'opening' } }
);

export const DealerLedger =
  mongoose.models.DealerLedger || mongoose.model('DealerLedger', dealerLedgerSchema);
