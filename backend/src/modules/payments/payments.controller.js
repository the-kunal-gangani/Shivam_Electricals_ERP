import { asyncHandler } from '../../utils/async-handler.js';
import { failure, success } from '../../utils/api-response.js';
import * as service from './payments.service.js';

function respond(res, result, status = 200) {
    if (result.error) {
        return failure(res, result.error.message, result.error.status, result.error.errors);
    }
    return success(res, result.data, status);
}

export const recordPayment = asyncHandler(async (req, res) => {
    return respond(res, await service.recordPayment(req.user, req.validated.body), 201);
});

export const voidPayment = asyncHandler(async (req, res) => {
    return respond(
        res,
        await service.voidPayment(req.user, req.validated.params.id, req.validated.body.reason)
    );
});

export const getPayment = asyncHandler(async (req, res) => {
    return respond(res, await service.getPayment(req.user, req.validated.params.id));
});

export const listPayments = asyncHandler(async (req, res) => {
    return respond(res, await service.listPayments(req.user, req.validated.query));
});