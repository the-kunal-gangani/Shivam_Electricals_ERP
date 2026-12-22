import { z } from 'zod';

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/, 'Invalid id');

const rupees = z
    .number()
    .min(0, 'Rate cannot be negative')
    .max(10000000, 'Rate is too large')
    .refine((value) => Math.abs(value * 100 - Math.round(value * 100)) < 1e-6, 'Use at most 2 decimal places');

const day = z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/, 'Use YYYY-MM-DD')
    .refine((value) => !Number.isNaN(Date.parse(`${value}T00:00:00+05:30`)), 'Not a valid date');

const lineInput = z.object({
    productId: objectId,
    variantId: objectId,
    qty: z.number().int().min(1, 'Quantity must be at least 1').max(1000000),
    rate: rupees.optional()
});

export const idParamsSchema = z.object({ id: objectId });

export const createBillSchema = z
    .object({
        dealerId: objectId,
        billType: z.enum(['wholesale', 'retail']).optional(),
        asDraft: z.boolean().default(false),
        note: z.string().trim().max(200).optional(),
        items: z.array(lineInput).min(1).max(100)
    })
    .refine((value) => new Set(value.items.map((item) => item.variantId)).size === value.items.length, {
        message: 'Add each item only once',
        path: ['items']
    });

export const finalizeSchema = z.object({
    billType: z.enum(['wholesale', 'retail']).optional(),
    rates: z.array(z.object({ itemId: objectId, rate: rupees })).max(100).default([])
});

export const cancelSchema = z.object({
    reason: z.string().trim().min(3, 'Add a short reason').max(200)
});

export const listQuerySchema = z.object({
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
    status: z.enum(['draft', 'final', 'cancelled']).optional(),
    dealerId: objectId.optional(),
    search: z.string().trim().max(40).optional(),
    from: day.optional(),
    to: day.optional()
});

export const referenceQuerySchema = z.object({ dealerId: objectId });