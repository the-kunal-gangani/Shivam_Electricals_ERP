import { Router } from 'express';
import { Permissions } from '../../common/permissions.js';
import { requireAuth, requirePermission } from '../../middleware/auth.js';
import { requireAnyPermission } from '../../middleware/any-permission.js';
import { requireRole } from '../../middleware/role.js';
import { validateRequest } from '../../middleware/validate-request.js';
import * as controller from './bills.controller.js';
import {
    cancelSchema,
    createBillSchema,
    finalizeSchema,
    idParamsSchema,
    listQuerySchema,
    referenceQuerySchema
} from './bills.schemas.js';

export const billsRouter = Router();

const canBill = requireAnyPermission(
    Permissions.CREATE_WHOLESALE_BILL,
    Permissions.CREATE_DRAFT_BILL,
    Permissions.CREATE_RETAIL_BILL
);

billsRouter.use(requireAuth);

billsRouter.get('/shop', canBill, controller.shopDetails);
billsRouter.get('/reference', canBill, validateRequest({ query: referenceQuerySchema }), controller.dealerReference);
billsRouter.get('/', canBill, validateRequest({ query: listQuerySchema }), controller.listBills);
billsRouter.post('/', canBill, validateRequest({ body: createBillSchema }), controller.createBill);

billsRouter.get('/:id', canBill, validateRequest({ params: idParamsSchema }), controller.getBill);
billsRouter.delete('/:id', canBill, validateRequest({ params: idParamsSchema }), controller.deleteDraft);

billsRouter.post(
    '/:id/finalize',
    requireRole('admin'),
    validateRequest({ params: idParamsSchema, body: finalizeSchema }),
    controller.finalizeDraft
);

billsRouter.post(
    '/:id/cancel',
    requirePermission(Permissions.CANCEL_BILL),
    validateRequest({ params: idParamsSchema, body: cancelSchema }),
    controller.cancelBill
);