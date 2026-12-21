import { Router } from 'express';
import { Permissions } from '../../common/permissions.js';
import { requireAuth, requirePermission } from '../../middleware/auth.js';
import { requireAnyPermission } from '../../middleware/any-permission.js';
import { requireRole } from '../../middleware/role.js';
import { validateRequest } from '../../middleware/validate-request.js';
import * as controller from './stock.controller.js';
import {
    adjustmentSchema,
    inwardSchema,
    ledgerQuerySchema,
    lowStockQuerySchema,
    reorderLevelSchema,
    variantParamsSchema
} from './stock.schemas.js';

export const stockRouter = Router();

stockRouter.use(requireAuth);

stockRouter.post(
    '/inward',
    requirePermission(Permissions.MANAGE_STOCK),
    validateRequest({ body: inwardSchema }),
    controller.recordInward
);

stockRouter.post(
    '/adjustments',
    requireRole('admin'),
    validateRequest({ body: adjustmentSchema }),
    controller.adjustStock
);

stockRouter.get(
    '/low',
    requireAnyPermission(Permissions.VIEW_STOCK, Permissions.MANAGE_STOCK, Permissions.MANAGE_PRODUCTS),
    validateRequest({ query: lowStockQuerySchema }),
    controller.listLowStock
);

stockRouter.get(
    '/ledger',
    requireRole('admin'),
    validateRequest({ query: ledgerQuerySchema }),
    controller.listLedger
);

stockRouter.patch(
    '/variants/:variantId/reorder-level',
    requirePermission(Permissions.MANAGE_PRODUCTS),
    validateRequest({ params: variantParamsSchema, body: reorderLevelSchema }),
    controller.setReorderLevel
);