import { Router } from 'express';
import { requireAuth } from '../../middleware/auth.js';
import { requireRole } from '../../middleware/role.js';
import { validateRequest } from '../../middleware/validate-request.js';
import * as controller from './returns.controller.js';
import { createReturnSchema, idParamsSchema, listQuerySchema } from './returns.schemas.js';

export const returnsRouter = Router();

returnsRouter.use(requireAuth, requireRole('admin'));

returnsRouter.get('/', validateRequest({ query: listQuerySchema }), controller.listReturns);
returnsRouter.post('/', validateRequest({ body: createReturnSchema }), controller.recordReturn);
returnsRouter.get('/:id', validateRequest({ params: idParamsSchema }), controller.getReturn);