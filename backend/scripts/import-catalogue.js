import 'dotenv/config';
import fs from 'node:fs';
import { pathToFileURL } from 'node:url';
import { z } from 'zod';
import { buildSearchText } from '../src/modules/products/products.utils.js';

const CHUNK_SIZE = 100;

const rowSchema = z.object({
  brand: z.string().trim().min(1),
  series: z.string().trim(),
  section: z.string().trim(),
  name: z.string().trim().min(1).max(160),
  code: z.string().trim().min(1).max(40),
  hsn: z.string().trim().max(12),
  variant: z.string().trim().min(1).max(40),
  price_kind: z.enum(['mrp', 'dealer']),
  price: z.string().trim(),
  pack_size: z.string().trim(),
  source_file: z.string().trim(),
  source_page: z.string().trim(),
  review: z.string().trim()
});

export function parseCsv(text) {
  const source = text.replace(/^\uFEFF/, '');
  const records = [];
  let record = [];
  let field = '';
  let quoted = false;

  for (let i = 0; i < source.length; i += 1) {
    const ch = source[i];
    if (quoted) {
      if (ch === '"' && source[i + 1] === '"') {
        field += '"';
        i += 1;
      } else if (ch === '"') {
        quoted = false;
      } else {
        field += ch;
      }
    } else if (ch === '"') {
      quoted = true;
    } else if (ch === ',') {
      record.push(field);
      field = '';
    } else if (ch === '\n') {
      record.push(field);
      records.push(record);
      record = [];
      field = '';
    } else if (ch !== '\r') {
      field += ch;
    }
  }
  if (field.length > 0 || record.length > 0) {
    record.push(field);
    records.push(record);
  }

  const [header, ...body] = records;
  if (!header) return { rows: [], malformed: 0 };
  const rows = [];
  let malformed = 0;
  for (const cells of body) {
    if (cells.length !== header.length) {
      malformed += 1;
      continue;
    }
    rows.push(Object.fromEntries(header.map((name, index) => [name, cells[index]])));
  }
  return { rows, malformed };
}

export const keyOf = (p) => `${p.brand}|${p.code}|${p.name}`;

export function buildPlan(csvRows) {
  const invalid = [];
  const products = new Map();
  let conflicts = 0;

  csvRows.forEach((raw, index) => {
    const line = index + 2;
    const parsed = rowSchema.safeParse(raw);
    if (!parsed.success) {
      invalid.push({ line, reason: parsed.error.issues[0].message });
      return;
    }
    const r = parsed.data;

    let pricePaise = null;
    if (r.price !== '') {
      const value = Number(r.price);
      const ok = Number.isFinite(value) && value >= 0 &&
        Math.abs(value * 100 - Math.round(value * 100)) < 1e-6;
      if (!ok) {
        invalid.push({ line, reason: `Bad price "${r.price}"` });
        return;
      }
      pricePaise = Math.round(value * 100);
    }

    const pack = r.pack_size === '' ? null : Number.parseInt(r.pack_size, 10);
    if (pack !== null && (!Number.isInteger(pack) || pack < 1)) {
      invalid.push({ line, reason: `Bad pack size "${r.pack_size}"` });
      return;
    }

    const key = keyOf(r);
    let product = products.get(key);
    if (!product) {
      product = {
        brand: r.brand,
        series: r.series || undefined,
        category: r.section || r.series || 'Uncategorised',
        name: r.name,
        code: r.code,
        hsn: r.hsn || undefined,
        packSize: pack ?? 1,
        variants: new Map(),
        flags: new Set(),
        file: r.source_file,
        page: r.source_page
      };
      products.set(key, product);
    }

    for (const flag of r.review.split(';').filter(Boolean)) product.flags.add(flag);
    if (pack === null) product.flags.add('pack-unknown');

    const variantKey = r.variant.toLowerCase();
    let variant = product.variants.get(variantKey);
    if (!variant) {
      variant = { label: r.variant, mrpPaise: null, dealerPricePaise: null };
      product.variants.set(variantKey, variant);
    }
    const column = r.price_kind === 'mrp' ? 'mrpPaise' : 'dealerPricePaise';
    if (pricePaise !== null) {
      if (variant[column] !== null && variant[column] !== pricePaise) {
        conflicts += 1;
        product.flags.add('duplicate-conflict');
      } else {
        variant[column] = pricePaise;
      }
    }
  });

  const list = [...products.values()].map((p) => ({
    ...p,
    variants: [...p.variants.values()],
    flags: [...p.flags].sort(),
    needsReview: p.flags.size > 0
  }));
  return { products: list, invalid, conflicts };
}

export function summarize(plan, malformed = 0) {
  const byBrand = {};
  let variants = 0;
  let flagged = 0;
  let unpriced = 0;
  for (const p of plan.products) {
    byBrand[p.brand] = (byBrand[p.brand] ?? 0) + 1;
    variants += p.variants.length;
    if (p.needsReview) flagged += 1;
    for (const v of p.variants) {
      if (v.mrpPaise === null && v.dealerPricePaise === null) unpriced += 1;
    }
  }
  return {
    products: plan.products.length,
    variants,
    productsNeedingReview: flagged,
    variantsWithNoCataloguePrice: unpriced,
    invalidRows: plan.invalid.length,
    malformedRows: malformed,
    priceConflicts: plan.conflicts,
    byBrand
  };
}

function* chunks(list, size) {
  for (let i = 0; i < list.length; i += size) yield list.slice(i, i + size);
}

function historyFor(productId, variants) {
  const entries = [];
  for (const v of variants) {
    if (v.mrpPaise !== null && v.mrpPaise !== undefined) {
      entries.push({ productId, variantId: v._id, field: 'mrp', oldPaise: null, newPaise: v.mrpPaise });
    }
    if (v.dealerPricePaise !== null && v.dealerPricePaise !== undefined) {
      entries.push({ productId, variantId: v._id, field: 'dealerPrice', oldPaise: null, newPaise: v.dealerPricePaise });
    }
  }
  return entries;
}

async function commit(plan, { updatePrices }) {
  const { default: mongoose } = await import('mongoose');
  const { Product } = await import('../src/models/product.js');
  const { RateHistory } = await import('../src/models/rate-history.js');

  if (!process.env.MONGODB_URI) throw new Error('MONGODB_URI is not set.');
  await mongoose.connect(process.env.MONGODB_URI, { serverSelectionTimeoutMS: 15000 });

  const admin = await mongoose.connection.collection('users').findOne({ role: 'admin' });
  if (!admin) throw new Error('No admin user found. Create the owner account first.');

  const totals = { created: 0, variantsAdded: 0, pricesSet: 0, untouched: 0 };

  for (const chunk of chunks(plan.products, CHUNK_SIZE)) {
    const existing = await Product.find({
      $or: chunk.map((p) => ({ brand: p.brand, code: p.code, name: p.name }))
    }).select('brand code name variants needsReview importMeta').lean();
    const existingByKey = new Map(existing.map((p) => [keyOf(p), p]));

    const session = await mongoose.startSession();
    try {
      let stats;
      await session.withTransaction(async () => {
        stats = { created: 0, variantsAdded: 0, pricesSet: 0, untouched: 0 };
        const inserts = [];
        const operations = [];
        const history = [];

        for (const p of chunk) {
          const found = existingByKey.get(keyOf(p));
          if (!found) {
            const productId = new mongoose.Types.ObjectId();
            const variants = p.variants.map((v) => ({
              _id: new mongoose.Types.ObjectId(),
              label: v.label,
              mrpPaise: v.mrpPaise,
              dealerPricePaise: v.dealerPricePaise,
              reorderLevel: 0
            }));
            inserts.push({
              _id: productId,
              brand: p.brand,
              series: p.series,
              category: p.category,
              name: p.name,
              code: p.code,
              hsn: p.hsn,
              unit: 'pcs',
              packSize: p.packSize,
              searchText: buildSearchText(p),
              needsReview: p.needsReview,
              importMeta: { file: p.file, page: p.page, review: p.flags },
              variants
            });
            history.push(...historyFor(productId, variants));
            stats.created += 1;
            continue;
          }

          let touched = false;
          for (const v of p.variants) {
            const current = found.variants.find((x) => x.label.toLowerCase() === v.label.toLowerCase());
            if (!current) {
              const variant = {
                _id: new mongoose.Types.ObjectId(),
                label: v.label,
                mrpPaise: v.mrpPaise,
                dealerPricePaise: v.dealerPricePaise,
                reorderLevel: 0,
                isActive: true
              };
              operations.push({
                updateOne: {
                  filter: { _id: found._id },
                  update: { $push: { variants: variant } }
                }
              });
              history.push(...historyFor(found._id, [variant]));
              stats.variantsAdded += 1;
              touched = true;
              continue;
            }

            const set = {};
            for (const [column, field] of [
              ['mrpPaise', 'mrp'],
              ['dealerPricePaise', 'dealerPrice']
            ]) {
              const next = v[column];
              if (next === null) continue;
              const previous = current[column] ?? null;
              if (previous === next) continue;
              if (previous === null || updatePrices) {
                set[`variants.$.${column}`] = next;
                history.push({
                  productId: found._id,
                  variantId: current._id,
                  field,
                  oldPaise: previous,
                  newPaise: next
                });
                stats.pricesSet += 1;
              }
            }
            if (Object.keys(set).length > 0) {
              operations.push({
                updateOne: {
                  filter: { _id: found._id, 'variants._id': current._id },
                  update: { $set: set }
                }
              });
              touched = true;
            }
          }
          if (!touched) stats.untouched += 1;
        }

        if (inserts.length > 0) await Product.insertMany(inserts, { session });
        if (operations.length > 0) await Product.bulkWrite(operations, { session, ordered: true });
        if (history.length > 0) {
          await RateHistory.insertMany(
            history.map((h) => ({ ...h, changedBy: admin._id, source: 'import' })),
            { session }
          );
        }
      });
      for (const key of Object.keys(totals)) totals[key] += stats[key];
    } finally {
      await session.endSession();
    }
    process.stdout.write('.');
  }

  process.stdout.write('\n');
  await mongoose.disconnect();
  return totals;
}

async function main() {
  const [file, ...flags] = process.argv.slice(2);
  if (!file) {
    console.error('Usage: node scripts/import-catalogue.js <catalogue_import.csv> [--commit] [--update-prices]');
    process.exit(1);
  }

  const { rows, malformed } = parseCsv(fs.readFileSync(file, 'utf8'));
  const plan = buildPlan(rows);
  const summary = summarize(plan, malformed);

  const reportPath = `${file}.report.json`;
  fs.writeFileSync(reportPath, JSON.stringify({ summary, invalid: plan.invalid.slice(0, 200) }, null, 2));
  console.log(JSON.stringify(summary, null, 2));
  console.log(`Report written to ${reportPath}`);

  if (!flags.includes('--commit')) {
    console.log('Dry run only. Add --commit to write to the database.');
    return;
  }

  const totals = await commit(plan, { updatePrices: flags.includes('--update-prices') });
  console.log('Import finished:', totals);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((error) => {
    console.error(error instanceof Error ? error.message : error);
    process.exit(1);
  });
}
