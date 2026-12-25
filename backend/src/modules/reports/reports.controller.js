import { asyncHandler } from '../../utils/async-handler.js';
import { failure, success } from '../../utils/api-response.js';
import * as service from './reports.service.js';

function respond(res, result, status = 200) {
    if (result.error) {
        return failure(res, result.error.message, result.error.status, result.error.errors);
    }
    return success(res, result.data, status);
}

function sendCsv(res, result) {
    if (result.error) {
        return failure(res, result.error.message, result.error.status, result.error.errors);
    }
    res.setHeader('Content-Type', 'text/csv; charset=utf-8');
    res.setHeader('Content-Disposition', `attachment; filename="${result.data.filename}"`);
    return res.status(200).send(result.data.csv);
}

export const summary = asyncHandler(async (req, res) => respond(res, await service.summary(req.validated.query)));
export const dailySales = asyncHandler(async (req, res) => respond(res, await service.dailySales(req.validated.query)));
export const topDealers = asyncHandler(async (req, res) => respond(res, await service.topDealers(req.validated.query)));
export const staffSales = asyncHandler(async (req, res) => respond(res, await service.staffSales(req.validated.query)));
export const outstanding = asyncHandler(async (req, res) => respond(res, await service.outstandingList(req.validated.query)));
export const mySummary = asyncHandler(async (req, res) => respond(res, await service.mySummary(req.user)));

export const exportBills = asyncHandler(async (req, res) => sendCsv(res, await service.exportBills(req.validated.query)));
export const exportPayments = asyncHandler(async (req, res) => sendCsv(res, await service.exportPayments(req.validated.query)));
export const exportOutstanding = asyncHandler(async (req, res) => sendCsv(res, await service.exportOutstanding()));
export const exportStock = asyncHandler(async (req, res) => sendCsv(res, await service.exportStock()));