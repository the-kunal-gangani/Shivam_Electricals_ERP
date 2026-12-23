import { z } from 'zod';

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/, 'Invalid id');

const rupees = z
    .number()
    .min(0, 'Rate cannot be negative')
    .max(10000000, 'Rate is too large')
    .refine((value) => Math.abs(value * 100 - Math.round(value * 100)) < 1e-6, 'Use at most 2 decimal places');

const qty = z.number().int().min(1, 'Quantity must be at least 1').max(1000000);

const returnedLine = z.object({ productId: objectId, variantId: objectId, qty, rate: rupees.optional() });
const replacementLine = z.object({ productId: objectId, variantId: objectId, qty });

const unique = (lines) => new Set(lines.map((line) => line.variantId)).size === lines.length;

export const idParamsSchema = z.object({ id: objectId });

export const createReturnSchema = z
    .object({
        dealerId: objectId,
        billId: objectId.optional(),
        outcome: z.enum(['credit', 'refund', 'replacement']),
        restock: z.boolean().default(true),
        reason: z.string().trim().min(3, 'Add a short reason').max(200),
        items: z.array(returnedLine).min(1).max(100),
        replacementItems: z.array(replacementLine).max(100).default([])
    })
    .refine((value) => unique(value.items), { message: 'Add each item only once', path: ['items'] })
    .refine((value) => unique(value.replacementItems), {
        message: 'Add each item only once',
        path: ['replacementItems']
    })
    .refine((value) => (value.outcome === 'replacement') === (value.replacementItems.length > 0), {
        message: 'Send replacement items only for a replacement',
        path: ['replacementItems']
    });

export const listQuerySchema = z.object({
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
    dealerId: objectId.optional()
});