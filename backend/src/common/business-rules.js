export const DEFAULT_CREDIT_LIMIT_PAISE = 10000000;

export const DealerTypes = Object.freeze({
  RETAIL: 'retail',
  WHOLESALE: 'wholesale',
  CONTRACTOR: 'contractor',
  WIREMAN: 'wireman',
  ARCHITECT: 'architect'
});

export const dealerTypeValues = Object.values(DealerTypes);

export const DealerTypeInfo = Object.freeze({
  retail: { label: 'Retail', defaultRate: 'retail' },
  wholesale: { label: 'Wholesale', defaultRate: 'wholesale' },
  contractor: { label: 'Contractor', defaultRate: 'manual' },
  wireman: { label: 'Wireman', defaultRate: 'manual' },
  architect: { label: 'Architect', defaultRate: 'manual' }
});
