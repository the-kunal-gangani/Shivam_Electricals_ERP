import { z } from 'zod';
import { STOCK_TYPES } from '../../models/stock-ledger.js';

const objectId = z.string().regex(/^[a-fA-F0-9]{24}$/, 'Invalid id');

const rupees = z
    .number()
    .min(0, 'Rate cannot be negative')
    .max(10000000, 'Rate is too large')
    .refine((value) => Math.abs(value * 100 - Math.round(value * 100)) < 1e-6, 'Use at most 2 decimal places');

const inwardLine = z.object({
    productId: objectId,
    variantId: objectId,
    qty: z.number().int().min(1, 'Quantity must be at least 1').max(1000000),
    unit: z.enum(['pieces', 'packs']).default('pieces'),
    buyingRate: rupees.nullable().optional()
});

export const inwardSchema = z
    .object({
        kind: z.enum(['purchase', 'opening']).default('purchase'),
        supplier: z.string().trim().max(80).optional(),
        reference: z.string().trim().max(60).optional(),
        note: z.string().trim().max(200).optional(),
        lines: z.array(inwardLine).min(1).max(100)
    })
    .refine((value) => new Set(value.lines.map((line) => line.variantId)).size === value.lines.length, {
        message: 'Each item can appear only once per entry',
        path: ['lines']
    });

export const adjustmentSchema = z.object({
    productId: objectId,
    variantId: objectId,
    qty: z
        .number()
        .int()
        .min(-1000000)
        .max(1000000)
        .refine((value) => value !== 0, 'Quantity cannot be zero'),
    reason: z.string().trim().min(3, 'Add a short reason').max(200)
});

export const variantParamsSchema = z.object({ variantId: objectId });

export const reorderLevelSchema = z.object({
    level: z.number().int().min(0).max(1000000)
});

export const ledgerQuerySchema = z.object({
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
    productId: objectId.optional(),
    variantId: objectId.optional(),
    type: z.enum(STOCK_TYPES).optional()
});

export const lowStockQuerySchema = z.object({
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20),
    search: z.string().trim().max(80).optional()
});