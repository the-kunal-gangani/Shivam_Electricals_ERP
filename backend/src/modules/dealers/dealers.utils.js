export function toPaise(rupees) {
  return Math.round(rupees * 100);
}

export function fromPaise(paise) {
  return paise === null || paise === undefined ? null : paise / 100;
}

export function normalizePhone(raw) {
  const digits = String(raw).replace(/\D/g, '');
  let local = null;
  if (digits.length === 10) local = digits;
  else if (digits.length === 12 && digits.startsWith('91')) local = digits.slice(2);
  else if (digits.length === 11 && digits.startsWith('0')) local = digits.slice(1);
  return local && /^[6-9]\d{9}$/.test(local) ? local : null;
}

export function escapeRegex(text) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

export function buildSearchText({ name, phone, city, gstin }) {
  return [name, phone, city, gstin].filter(Boolean).join(' ').toLowerCase();
}

export function searchClauses(search) {
  const tokens = (search ?? '')
    .toLowerCase()
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 6);

  return tokens.map((token) => ({ searchText: { $regex: escapeRegex(token) } }));
}

export function fail(status, message, errors = {}) {
  return { error: { status, message, errors } };
}
