import { z } from 'zod';

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/, 'Invalid id');

const twoDecimals = (value) => Math.abs(value * 100 - Math.round(value * 100)) < 1e-6;

const amount = z
    .number()
    .min(0.01, 'Amount must be more than zero')
    .max(100000000, 'Amount is too large')
    .refine(twoDecimals, 'Use at most 2 decimal places');

const discount = z
    .number()
    .min(0, 'Discount cannot be negative')
    .max(100000000, 'Discount is too large')
    .refine(twoDecimals, 'Use at most 2 decimal places');

const day = z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/, 'Use YYYY-MM-DD')
    .refine((value) => !Number.isNaN(Date.parse(`${value}T00:00:00+05:30`)), 'Not a valid date');

export const idParamsSchema = z.object({ id: objectId });

export const createPaymentSchema = z.object({
    dealerId: objectId,
    amount,
    discount: discount.default(0),
    mode: z.enum(['cash', 'upi', 'bank', 'cheque', 'other']),
    reference: z.string().trim().max(60).optional(),
    note: z.string().trim().max(200).optional(),
    receivedOn: day.optional()
});

export const voidSchema = z.object({
    reason: z.string().trim().min(3, 'Add a short reason').max(200)
});

export const listQuerySchema = z.object({
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
    dealerId: objectId.optional(),
    status: z.enum(['active', 'void']).optional(),
    from: day.optional(),
    to: day.optional()
});