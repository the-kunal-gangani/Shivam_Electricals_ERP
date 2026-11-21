import { asyncHandler } from '../../utils/async-handler.js';
import { failure, success } from '../../utils/api-response.js';
import * as service from './dealers.service.js';

function respond(res, result, status = 200) {
  if (result.error) {
    return failure(res, result.error.message, result.error.status, result.error.errors);
  }
  return success(res, result.data, status);
}

export const listTypes = asyncHandler(async (req, res) => {
  return respond(res, service.listTypes());
});

export const listDealers = asyncHandler(async (req, res) => {
  return respond(res, await service.listDealers(req.user, req.validated.query));
});

export const getDealer = asyncHandler(async (req, res) => {
  return respond(res, await service.getDealer(req.user, req.validated.params.id));
});

export const createDealer = asyncHandler(async (req, res) => {
  return respond(res, await service.createDealer(req.user, req.validated.body), 201);
});

export const updateDealer = asyncHandler(async (req, res) => {
  return respond(
    res,
    await service.updateDealer(req.user, req.validated.params.id, req.validated.body)
  );
});

export const setOpeningBalance = asyncHandler(async (req, res) => {
  return respond(
    res,
    await service.setOpeningBalance(req.user, req.validated.params.id, req.validated.body)
  );
});

export const addAdjustment = asyncHandler(async (req, res) => {
  return respond(
    res,
    await service.addAdjustment(req.user, req.validated.params.id, req.validated.body)
  );
});

export const listLedger = asyncHandler(async (req, res) => {
  return respond(
    res,
    await service.listLedger(req.validated.params.id, req.validated.query)
  );
});
