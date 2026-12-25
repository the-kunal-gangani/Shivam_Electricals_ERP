import { z } from 'zod';
import { spanInDays } from './reports.utils.js';

const day = z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/, 'Use YYYY-MM-DD')
    .refine((value) => !Number.isNaN(Date.parse(`${value}T00:00:00+05:30`)), 'Not a valid date');

const MAX_DAYS = 400;

export const rangeQuerySchema = z
    .object({ from: day.optional(), to: day.optional() })
    .refine((value) => !value.from || !value.to || value.from <= value.to, {
        message: 'From must be on or before To',
        path: ['from']
    })
    .refine((value) => !value.from || !value.to || spanInDays(value.from, value.to) <= MAX_DAYS, {
        message: `Choose at most ${MAX_DAYS} days`,
        path: ['to']
    });

export const topQuerySchema = z
    .object({
        from: day.optional(),
        to: day.optional(),
        limit: z.coerce.number().int().min(1).max(50).default(10)
    })
    .refine((value) => !value.from || !value.to || value.from <= value.to, {
        message: 'From must be on or before To',
        path: ['from']
    })
    .refine((value) => !value.from || !value.to || spanInDays(value.from, value.to) <= MAX_DAYS, {
        message: `Choose at most ${MAX_DAYS} days`,
        path: ['to']
    });

export const outstandingQuerySchema = z.object({
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(20)
});