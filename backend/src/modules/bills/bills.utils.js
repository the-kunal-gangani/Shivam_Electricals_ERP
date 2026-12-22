export function financialYear(date = new Date()) {
    const ist = new Date(date.getTime() + 5.5 * 60 * 60 * 1000);
    const year = ist.getUTCFullYear();
    const start = ist.getUTCMonth() >= 3 ? year : year - 1;
    const pad = (value) => String(value % 100).padStart(2, '0');
    return `${pad(start)}-${pad(start + 1)}`;
}

export function formatNumber(prefix, fy, seq) {
    return `${prefix}/${fy}/${String(seq).padStart(4, '0')}`;
}

export function istDayRange(from, to) {
    const range = {};
    if (from) range.$gte = new Date(`${from}T00:00:00+05:30`);
    if (to) {
        const end = new Date(`${to}T00:00:00+05:30`);
        end.setUTCDate(end.getUTCDate() + 1);
        range.$lt = end;
    }
    return range;
}

export function lineAmount(qty, ratePaise) {
    return qty * ratePaise;
}

export function fail(status, message, errors = {}) {
    return { error: { status, message, errors } };
}

export class BillRuleError extends Error {
    constructor(message, status = 409) {
        super(message);
        this.name = 'BillRuleError';
        this.status = status;
    }
}