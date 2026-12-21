export function toPieces(qty, unit, packSize) {
    return unit === 'packs' ? qty * Math.max(1, packSize ?? 1) : qty;
}

export function isLow(variant) {
    const level = variant.reorderLevel ?? 0;
    return level > 0 && (variant.stockQty ?? 0) <= level;
}

export function fail(status, message, errors = {}) {
    return { error: { status, message, errors } };
}

export class StockRuleError extends Error {
    constructor(message) {
        super(message);
        this.name = 'StockRuleError';
    }
}

export function isDuplicateKey(error) {
    return error?.code === 11000;
}