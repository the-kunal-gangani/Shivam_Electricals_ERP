import { asyncHandler } from '../../utils/async-handler.js';
import { failure, success } from '../../utils/api-response.js';
import * as service from './stock.service.js';

function respond(res, result, status = 200) {
    if (result.error) {
        return failure(res, result.error.message, result.error.status, result.error.errors);
    }
    return success(res, result.data, status);
}

export const recordInward = asyncHandler(async (req, res) => {
    return respond(res, await service.recordInward(req.user, req.validated.body), 201);
});

export const adjustStock = asyncHandler(async (req, res) => {
    return respond(res, await service.adjustStock(req.user, req.validated.body));
});

export const setReorderLevel = asyncHandler(async (req, res) => {
    return respond(
        res,
        await service.setReorderLevel(req.validated.params.variantId, req.validated.body.level)
    );
});

export const listLedger = asyncHandler(async (req, res) => {
    return respond(res, await service.listLedger(req.validated.query));
});

export const listLowStock = asyncHandler(async (req, res) => {
    return respond(res, await service.listLowStock(req.validated.query));
});