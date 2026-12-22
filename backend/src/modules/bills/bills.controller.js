import { asyncHandler } from '../../utils/async-handler.js';
import { failure, success } from '../../utils/api-response.js';
import * as service from './bills.service.js';

function respond(res, result, status = 200) {
    if (result.error) {
        return failure(res, result.error.message, result.error.status, result.error.errors);
    }
    return success(res, result.data, status);
}

export const createBill = asyncHandler(async (req, res) => {
    return respond(res, await service.createBill(req.user, req.validated.body), 201);
});

export const finalizeDraft = asyncHandler(async (req, res) => {
    return respond(res, await service.finalizeDraft(req.user, req.validated.params.id, req.validated.body));
});

export const cancelBill = asyncHandler(async (req, res) => {
    return respond(
        res,
        await service.cancelBill(req.user, req.validated.params.id, req.validated.body.reason)
    );
});

export const deleteDraft = asyncHandler(async (req, res) => {
    return respond(res, await service.deleteDraft(req.user, req.validated.params.id));
});

export const getBill = asyncHandler(async (req, res) => {
    return respond(res, await service.getBill(req.user, req.validated.params.id));
});

export const listBills = asyncHandler(async (req, res) => {
    return respond(res, await service.listBills(req.user, req.validated.query));
});

export const dealerReference = asyncHandler(async (req, res) => {
    return respond(res, await service.dealerReference(req.user, req.validated.query.dealerId));
});

export const shopDetails = asyncHandler(async (req, res) => {
    return respond(res, service.shopDetails());
});