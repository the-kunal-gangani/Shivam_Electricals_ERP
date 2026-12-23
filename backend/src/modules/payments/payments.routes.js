import { Router } from 'express';
import { Permissions } from '../../common/permissions.js';
import { requireAuth, requirePermission } from '../../middleware/auth.js';
import { requireRole } from '../../middleware/role.js';
import { validateRequest } from '../../middleware/validate-request.js';
import * as controller from './payments.controller.js';
import { createPaymentSchema, idParamsSchema, listQuerySchema, voidSchema } from './payments.schemas.js';

export const paymentsRouter = Router();

const canRecord = requirePermission(Permissions.RECORD_PAYMENTS);

paymentsRouter.use(requireAuth);

paymentsRouter.get('/', canRecord, validateRequest({ query: listQuerySchema }), controller.listPayments);
paymentsRouter.post('/', canRecord, validateRequest({ body: createPaymentSchema }), controller.recordPayment);
paymentsRouter.get('/:id', canRecord, validateRequest({ params: idParamsSchema }), controller.getPayment);

paymentsRouter.post(
    '/:id/void',
    requireRole('admin'),
    validateRequest({ params: idParamsSchema, body: voidSchema }),
    controller.voidPayment
);