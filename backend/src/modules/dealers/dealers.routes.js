import { Router } from 'express';
import { Permissions } from '../../common/permissions.js';
import { requireAuth, requirePermission } from '../../middleware/auth.js';
import { requireAnyPermission } from '../../middleware/any-permission.js';
import { requireRole } from '../../middleware/role.js';
import { validateRequest } from '../../middleware/validate-request.js';
import * as controller from './dealers.controller.js';
import {
  adjustmentSchema,
  createDealerSchema,
  idParamsSchema,
  ledgerQuerySchema,
  listQuerySchema,
  openingBalanceSchema,
  updateDealerSchema
} from './dealers.schemas.js';

export const dealersRouter = Router();

const canRead = requireAnyPermission(
  Permissions.MANAGE_DEALERS,
  Permissions.CREATE_WHOLESALE_BILL,
  Permissions.CREATE_DRAFT_BILL,
  Permissions.RECORD_PAYMENTS
);

const canManage = requirePermission(Permissions.MANAGE_DEALERS);
const adminOnly = requireRole('admin');

dealersRouter.use(requireAuth);

dealersRouter.get(
  '/',
  canRead,
  validateRequest({ query: listQuerySchema }),
  controller.listDealers
);
dealersRouter.get('/types', canRead, controller.listTypes);

dealersRouter.post(
  '/',
  canManage,
  validateRequest({ body: createDealerSchema }),
  controller.createDealer
);

dealersRouter.get(
  '/:id',
  canRead,
  validateRequest({ params: idParamsSchema }),
  controller.getDealer
);

dealersRouter.patch(
  '/:id',
  canManage,
  validateRequest({ params: idParamsSchema, body: updateDealerSchema }),
  controller.updateDealer
);

dealersRouter.post(
  '/:id/opening-balance',
  adminOnly,
  validateRequest({ params: idParamsSchema, body: openingBalanceSchema }),
  controller.setOpeningBalance
);

dealersRouter.post(
  '/:id/adjustments',
  adminOnly,
  validateRequest({ params: idParamsSchema, body: adjustmentSchema }),
  controller.addAdjustment
);

dealersRouter.get(
  '/:id/ledger',
  adminOnly,
  validateRequest({ params: idParamsSchema, query: ledgerQuerySchema }),
  controller.listLedger
);
