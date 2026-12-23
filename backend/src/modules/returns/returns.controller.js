import { asyncHandler } from '../../utils/async-handler.js';
import { failure, success } from '../../utils/api-response.js';
import * as service from './returns.service.js';

function respond(res, result, status = 200) {
    if (result.error) {
        return failure(res, result.error.message, result.error.status, result.error.errors);
    }
    return success(res, result.data, status);
}

export const recordReturn = asyncHandler(async (req, res) => {
    return respond(res, await service.recordReturn(req.user, req.validated.body), 201);
});

export const getReturn = asyncHandler(async (req, res) => {
    return respond(res, await service.getReturn(req.validated.params.id));
});

export const listReturns = asyncHandler(async (req, res) => {
    return respond(res, await service.listReturns(req.validated.query));
});