import { istDayRange } from '../bills/bills.utils.js';

export function todayIst() {
    return new Date(Date.now() + 5.5 * 60 * 60 * 1000).toISOString().slice(0, 10);
}

export function shiftDay(day, delta) {
    const date = new Date(`${day}T00:00:00Z`);
    date.setUTCDate(date.getUTCDate() + delta);
    return date.toISOString().slice(0, 10);
}

export function monthStart(day) {
    return `${day.slice(0, 8)}01`;
}

export function resolveRange(from, to, defaultDays = 1) {
    const end = to ?? todayIst();
    const start = from ?? shiftDay(end, -(defaultDays - 1));
    return { from: start, to: end, range: istDayRange(start, end) };
}

export function listDays(from, to) {
    const days = [];
    for (let day = from; day <= to; day = shiftDay(day, 1)) days.push(day);
    return days;
}

export function spanInDays(from, to) {
    return Math.round((Date.parse(`${to}T00:00:00Z`) - Date.parse(`${from}T00:00:00Z`)) / 86400000) + 1;
}

export function percent(part, whole) {
    if (!whole) return null;
    return Math.round((part / whole) * 1000) / 10;
}

export function csvCell(value) {
    if (value === null || value === undefined) return '';
    let text = String(value);
    if (/^[=+\-@\t\r]/.test(text)) text = `'${text}`;
    return /[",\n\r]/.test(text) ? `"${text.replace(/"/g, '""')}"` : text;
}

export function toCsv(columns, rows) {
    const header = columns.map((column) => csvCell(column.label)).join(',');
    const lines = rows.map((row) => columns.map((column) => csvCell(column.value(row))).join(','));
    return `\uFEFF${[header, ...lines].join('\r\n')}\r\n`;
}

export function istText(date) {
    return date ? new Date(date).toLocaleString('en-IN', { timeZone: 'Asia/Kolkata', hour12: false }) : '';
}