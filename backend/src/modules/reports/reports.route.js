import { Router } from 'express';
import { Permissions } from '../../common/permissions.js';
import { requireAuth, requirePermission } from '../../middleware/auth.js';
import { requireAnyPermission } from '../../middleware/any-permission.js';
import { requireRole } from '../../middleware/role.js';
import { validateRequest } from '../../middleware/validate-request.js';
import * as controller from './reports.controller.js';
import { outstandingQuerySchema, rangeQuerySchema, topQuerySchema } from './reports.schemas.js';

export const reportsRouter = Router();

const ownerOnly = requireRole('admin');
const canExport = requirePermission(Permissions.EXPORT_DATA);

reportsRouter.use(requireAuth);

reportsRouter.get(
    '/my-summary',
    requireAnyPermission(Permissions.CREATE_WHOLESALE_BILL, Permissions.CREATE_DRAFT_BILL),
    controller.mySummary
);

reportsRouter.get('/summary', ownerOnly, validateRequest({ query: rangeQuerySchema }), controller.summary);
reportsRouter.get('/daily-sales', ownerOnly, validateRequest({ query: rangeQuerySchema }), controller.dailySales);
reportsRouter.get('/top-dealers', ownerOnly, validateRequest({ query: topQuerySchema }), controller.topDealers);
reportsRouter.get('/staff-sales', ownerOnly, validateRequest({ query: rangeQuerySchema }), controller.staffSales);
reportsRouter.get('/outstanding', ownerOnly, validateRequest({ query: outstandingQuerySchema }), controller.outstanding);

reportsRouter.get('/export/bills', canExport, validateRequest({ query: rangeQuerySchema }), controller.exportBills);
reportsRouter.get('/export/payments', canExport, validateRequest({ query: rangeQuerySchema }), controller.exportPayments);
reportsRouter.get('/export/outstanding', canExport, controller.exportOutstanding);
reportsRouter.get('/export/stock', canExport, controller.exportStock);