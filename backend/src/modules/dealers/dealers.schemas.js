import { z } from 'zod';
import { dealerTypeValues } from '../../common/business-rules.js';

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/, 'Invalid id');
const twoDecimals = (value) => Math.abs(value * 100 - Math.round(value * 100)) < 1e-6;

const rupees = z
  .number()
  .min(0, 'Amount cannot be negative')
  .max(100000000, 'Amount is too large')
  .refine(twoDecimals, 'Use at most 2 decimal places');

const signedRupees = z
  .number()
  .min(-100000000, 'Amount is too large')
  .max(100000000, 'Amount is too large')
  .refine((value) => value !== 0, 'Amount cannot be zero')
  .refine(twoDecimals, 'Use at most 2 decimal places');

const gstin = z
  .string()
  .trim()
  .toUpperCase()
  .regex(
    /^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$/,
    'Enter a valid 15-character GST number'
  );

const boolString = z
  .enum(['true', 'false'])
  .optional()
  .transform((value) => value === 'true');

const profileFields = {
  name: z.string().trim().min(2, 'Enter a name').max(120),
  phone: z.string().trim().min(1, 'Enter a phone number').max(20),
  gstin,
  address: z.string().trim().max(200),
  city: z.string().trim().max(60),
  notes: z.string().trim().max(300)
};

export const idParamsSchema = z.object({ id: objectId });

export const listQuerySchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  search: z.string().trim().max(80).optional(),
  dealerType: z.enum(dealerTypeValues).optional(),
  owing: boolString,
  includeInactive: boolString
});

export const ledgerQuerySchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20)
});

export const createDealerSchema = z.object({
  name: profileFields.name,
  dealerType: z.enum(dealerTypeValues),
  phone: profileFields.phone.optional(),
  gstin: profileFields.gstin.optional(),
  address: profileFields.address.optional(),
  city: profileFields.city.optional(),
  notes: profileFields.notes.optional(),
  creditLimit: rupees.nullable().optional()
});

export const updateDealerSchema = z
  .object({
    name: profileFields.name.optional(),
    phone: profileFields.phone.optional(),
    gstin: profileFields.gstin.optional(),
    address: profileFields.address.optional(),
    city: profileFields.city.optional(),
    notes: profileFields.notes.optional(),
    dealerType: z.enum(dealerTypeValues).optional(),
    creditLimit: rupees.nullable().optional(),
    isActive: z.boolean().optional()
  })
  .refine((value) => Object.keys(value).length > 0, {
    message: 'Nothing to update'
  });

export const openingBalanceSchema = z.object({
  amount: rupees,
  note: z.string().trim().max(200).optional()
});

export const adjustmentSchema = z.object({
  amount: signedRupees,
  note: z.string().trim().min(3, 'Add a short reason').max(200)
});
