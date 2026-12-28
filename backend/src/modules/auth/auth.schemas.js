import { z } from 'zod';

export const loginSchema = z.object({
  identifier: z.string().trim().min(1),
  password: z.string().min(1)
});

export const registerStaffSchema = z.object({
  name: z.string().trim().min(2).max(80),
  email: z.string().trim().email().toLowerCase().optional(),
  phone: z.string().trim().min(1).optional(),
  password: z.string().min(8).max(128)
}).refine((value) => Boolean(value.email) || Boolean(value.phone), {
  message: 'Email or phone is required.',
  path: ['email']
});

export const refreshSchema = z.object({
  refreshToken: z.string().min(20).max(200)
});

export const logoutSchema = z.object({
  refreshToken: z.string().max(200).nullish()
});
