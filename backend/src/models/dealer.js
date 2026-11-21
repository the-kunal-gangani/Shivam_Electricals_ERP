import mongoose from 'mongoose';
import { dealerTypeValues } from '../common/business-rules.js';
import { buildSearchText } from '../modules/dealers/dealers.utils.js';

const { Schema } = mongoose;

const wholePaise = (extra = {}) => ({
  type: Number,
  validate: {
    validator: (value) => value === null || Number.isInteger(value),
    message: 'Amount must be a whole number of paise.'
  },
  ...extra
});

const dealerSchema = new Schema(
  {
    name: { type: String, required: true, trim: true },
    phone: { type: String, trim: true, unique: true, sparse: true },
    dealerType: { type: String, enum: dealerTypeValues, required: true },
    gstin: { type: String, trim: true, uppercase: true },
    address: { type: String, trim: true },
    city: { type: String, trim: true },
    notes: { type: String, trim: true },
    creditLimitPaise: wholePaise({ default: null, min: 0 }),
    balancePaise: wholePaise({ default: 0 }),
    isActive: { type: Boolean, default: true },
    searchText: { type: String, select: false }
  },
  { timestamps: true }
);

dealerSchema.index({ name: 1, _id: 1 });
dealerSchema.index({ dealerType: 1 });

dealerSchema.pre('save', function () {
  this.searchText = buildSearchText(this);
});

export const Dealer = mongoose.models.Dealer || mongoose.model('Dealer', dealerSchema);
