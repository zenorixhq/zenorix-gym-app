import fs from "fs";
import path from "path";
import crypto from "crypto";
import { neon } from "@neondatabase/serverless";
import {
  HeroSlide,
  Product,
  Review,
  SiteSettings,
  Statistic,
  StoreData,
} from "./types";

const DATA_DIR = path.join(process.cwd(), "data");
const DATA_FILE = path.join(DATA_DIR, "store.json");

const DEFAULT_DATA: StoreData = {
  products: [
    {
      id: "cmv6ktpxa0000l406cxfjxarf",
      modelName: "IPHONE 15 PRO",
      category: "iphone",
      condition: "used",
      description:
        "IPHONE 15 PRO 256 GB 100 BH UNUSED CONDITION 1 MONTH CHECKING WARRANTY 2 YEAR SERVICE WARRANTY",
      specsLine: "256 GB · BLACK TITANIUM · 100 BH",
      storage: "256 GB",
      color: "BLACK TITANIUM",
      batteryHealth: "100 BH",
      warrantyMonths: 24,
      price: 71999,
      branch: "Kochi",
      images: ["/images/iphone-15-pro.jpg"],
      active: true,
      createdAt: "2026-01-15T10:00:00.000Z",
      updatedAt: "2026-01-15T10:00:00.000Z",
    },
  ],
  heroSlides: [
    {
      id: "slide-1",
      order: 0,
      title: "Hello Store Kochi Flagship",
      subtitle: "Minimalist Apple Showroom",
      imageUrl: "/images/hero-1.jpg",
      active: true,
    },
    {
      id: "slide-2",
      order: 1,
      title: "Certified Apple Devices",
      subtitle: "Inspected & Warranted",
      imageUrl: "/images/hero-2.jpg",
      active: true,
    },
  ],
  reviews: [],
  statistics: [],
  siteSettings: {
    siteName: "HELLO STORE.IN",
    siteTagline: "Premium Apple Devices Across Kerala",
    whatsappNumber: "8089 833 933",
    defaultWhatsappMessage: "Hi, I'm interested in this product.",
    heroOverline: "APPLE RESELLER · KERALA",
    heroTitle: "Apple Devices",
    heroTitleMuted: "Kerala.",
    heroSubtitle:
      "iPhones, MacBooks and iPads. New and pre-owned. Every device comes with warranty. Five stores across Kerala.",
    productsOverline: "FEATURED",
    productsTitle: "Our Collection",
    reviewsOverline: "CUSTOMER REVIEWS",
    reviewsTitle: "What Our Customers Say",
    statsOverline: "TRUSTED ACROSS KERALA",
    statsTitle: "By The Numbers",
  },
};

export function generateId(): string {
  return crypto.randomBytes(8).toString("hex");
}

// ============================================================================
// Neon PostgreSQL Backend (used when DATABASE_URL is set)
// ============================================================================
let schemaReadyPromise: Promise<void> | null = null;

function getSql() {
  const url = process.env.DATABASE_URL;
  if (!url) return null;
  return neon(url);
}

async function ensureSchema(): Promise<void> {
  const sql = getSql();
  if (!sql) return;
  if (schemaReadyPromise) return schemaReadyPromise;

  schemaReadyPromise = (async () => {
    await sql`
      CREATE TABLE IF NOT EXISTS products (
        id TEXT PRIMARY KEY,
        model_name TEXT NOT NULL,
        category TEXT NOT NULL,
        condition TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        specs_line TEXT NOT NULL DEFAULT '',
        storage TEXT NOT NULL DEFAULT '',
        color TEXT NOT NULL DEFAULT '',
        battery_health TEXT NOT NULL DEFAULT '',
        warranty_months INTEGER NOT NULL DEFAULT 24,
        price INTEGER NOT NULL,
        branch TEXT NOT NULL DEFAULT 'Kochi',
        min_price_filter INTEGER,
        max_price_filter INTEGER,
        images JSONB NOT NULL DEFAULT '[]'::jsonb,
        active BOOLEAN NOT NULL DEFAULT true,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      )
    `;

    await sql`
      CREATE TABLE IF NOT EXISTS hero_slides (
        id TEXT PRIMARY KEY,
        sort_order INTEGER NOT NULL DEFAULT 0,
        title TEXT NOT NULL DEFAULT '',
        subtitle TEXT NOT NULL DEFAULT '',
        image_url TEXT NOT NULL,
        active BOOLEAN NOT NULL DEFAULT true
      )
    `;

    await sql`
      CREATE TABLE IF NOT EXISTS reviews (
        id TEXT PRIMARY KEY,
        customer_name TEXT NOT NULL,
        branch TEXT NOT NULL DEFAULT 'Kochi',
        rating INTEGER NOT NULL DEFAULT 5,
        comment TEXT NOT NULL,
        approved BOOLEAN NOT NULL DEFAULT false,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      )
    `;

    await sql`
      CREATE TABLE IF NOT EXISTS statistics (
        id TEXT PRIMARY KEY,
        label TEXT NOT NULL,
        value TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    `;

    await sql`
      CREATE TABLE IF NOT EXISTS site_settings (
        id INTEGER PRIMARY KEY DEFAULT 1,
        data JSONB NOT NULL
      )
    `;

    // Seed initial data if empty
    const [{ count: productCount }] = (await sql`
      SELECT COUNT(*)::int AS count FROM products
    `) as { count: number }[];
    if (productCount === 0) {
      const p = DEFAULT_DATA.products[0];
      await sql`
        INSERT INTO products (
          id, model_name, category, condition, description, specs_line,
          storage, color, battery_health, warranty_months, price, branch,
          images, active, created_at, updated_at
        ) VALUES (
          ${p.id}, ${p.modelName}, ${p.category}, ${p.condition}, ${p.description}, ${p.specsLine},
          ${p.storage}, ${p.color}, ${p.batteryHealth}, ${p.warrantyMonths}, ${p.price}, ${p.branch},
          ${JSON.stringify(p.images)}::jsonb, ${p.active}, ${p.createdAt}, ${p.updatedAt}
        )
        ON CONFLICT (id) DO NOTHING
      `;
    }

    const [{ count: slideCount }] = (await sql`
      SELECT COUNT(*)::int AS count FROM hero_slides
    `) as { count: number }[];
    if (slideCount === 0) {
      for (const s of DEFAULT_DATA.heroSlides) {
        await sql`
          INSERT INTO hero_slides (id, sort_order, title, subtitle, image_url, active)
          VALUES (${s.id}, ${s.order}, ${s.title}, ${s.subtitle}, ${s.imageUrl}, ${s.active})
          ON CONFLICT (id) DO NOTHING
        `;
      }
    }

    const [{ count: settingsCount }] = (await sql`
      SELECT COUNT(*)::int AS count FROM site_settings WHERE id = 1
    `) as { count: number }[];
    if (settingsCount === 0) {
      await sql`
        INSERT INTO site_settings (id, data)
        VALUES (1, ${JSON.stringify(DEFAULT_DATA.siteSettings)}::jsonb)
        ON CONFLICT (id) DO NOTHING
      `;
    }
  })();

  return schemaReadyPromise;
}

function mapProductRow(row: Record<string, unknown>): Product {
  return {
    id: String(row.id),
    modelName: String(row.model_name),
    category: row.category as Product["category"],
    condition: row.condition as Product["condition"],
    description: String(row.description ?? ""),
    specsLine: String(row.specs_line ?? ""),
    storage: String(row.storage ?? ""),
    color: String(row.color ?? ""),
    batteryHealth: String(row.battery_health ?? ""),
    warrantyMonths: Number(row.warranty_months ?? 24),
    price: Number(row.price),
    branch: row.branch as Product["branch"],
    minPriceFilter:
      row.min_price_filter != null ? Number(row.min_price_filter) : undefined,
    maxPriceFilter:
      row.max_price_filter != null ? Number(row.max_price_filter) : undefined,
    images: Array.isArray(row.images) ? (row.images as string[]) : [],
    active: Boolean(row.active),
    createdAt: new Date(String(row.created_at)).toISOString(),
    updatedAt: new Date(String(row.updated_at)).toISOString(),
  };
}

// ============================================================================
// Local JSON Fallback (used when DATABASE_URL is not configured)
// ============================================================================
let memoryStore: StoreData | null = null;

function readLocalStore(): StoreData {
  if (memoryStore) return memoryStore;
  try {
    if (fs.existsSync(DATA_FILE)) {
      const raw = fs.readFileSync(DATA_FILE, "utf8");
      const parsed = JSON.parse(raw) as StoreData;
      memoryStore = {
        products: parsed.products ?? DEFAULT_DATA.products,
        heroSlides: parsed.heroSlides ?? DEFAULT_DATA.heroSlides,
        reviews: parsed.reviews ?? DEFAULT_DATA.reviews,
        statistics: parsed.statistics ?? DEFAULT_DATA.statistics,
        siteSettings: {
          ...DEFAULT_DATA.siteSettings,
          ...(parsed.siteSettings ?? {}),
        },
      };
      return memoryStore;
    }
  } catch {
    // Fallback
  }
  memoryStore = structuredClone(DEFAULT_DATA);
  writeLocalStore(memoryStore);
  return memoryStore;
}

function writeLocalStore(data: StoreData): void {
  memoryStore = data;
  try {
    if (!fs.existsSync(DATA_DIR)) {
      fs.mkdirSync(DATA_DIR, { recursive: true });
    }
    fs.writeFileSync(DATA_FILE, JSON.stringify(data, null, 2), "utf8");
  } catch {
    // Read-only filesystem
  }
}

// ============================================================================
// Public Async Repository API
// ============================================================================

export async function getProducts(onlyActive = false): Promise<Product[]> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = onlyActive
      ? await sql`SELECT * FROM products WHERE active = true ORDER BY created_at DESC`
      : await sql`SELECT * FROM products ORDER BY created_at DESC`;
    return (rows as Record<string, unknown>[]).map(mapProductRow);
  }
  const list = [...readLocalStore().products].sort(
    (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
  );
  return onlyActive ? list.filter((p) => p.active) : list;
}

export async function getProductById(id: string): Promise<Product | undefined> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      SELECT * FROM products WHERE id = ${id} LIMIT 1
    `) as Record<string, unknown>[];
    return rows[0] ? mapProductRow(rows[0]) : undefined;
  }
  return readLocalStore().products.find((p) => p.id === id);
}

export async function createProduct(
  input: Omit<Product, "id" | "createdAt" | "updatedAt">
): Promise<Product> {
  const sql = getSql();
  const id = generateId();
  const now = new Date().toISOString();

  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      INSERT INTO products (
        id, model_name, category, condition, description, specs_line,
        storage, color, battery_health, warranty_months, price, branch,
        min_price_filter, max_price_filter, images, active, created_at, updated_at
      ) VALUES (
        ${id}, ${input.modelName}, ${input.category}, ${input.condition}, ${input.description}, ${input.specsLine},
        ${input.storage}, ${input.color}, ${input.batteryHealth}, ${input.warrantyMonths}, ${input.price}, ${input.branch},
        ${input.minPriceFilter ?? null}, ${input.maxPriceFilter ?? null}, ${JSON.stringify(input.images)}::jsonb, ${input.active}, ${now}, ${now}
      )
      RETURNING *
    `) as Record<string, unknown>[];
    return mapProductRow(rows[0]);
  }

  const store = readLocalStore();
  const product: Product = { ...input, id, createdAt: now, updatedAt: now };
  store.products.unshift(product);
  writeLocalStore(store);
  return product;
}

export async function updateProduct(
  id: string,
  input: Partial<Omit<Product, "id" | "createdAt">>
): Promise<Product | null> {
  const existing = await getProductById(id);
  if (!existing) return null;

  const merged: Product = {
    ...existing,
    ...input,
    id,
    updatedAt: new Date().toISOString(),
  };

  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      UPDATE products SET
        model_name = ${merged.modelName},
        category = ${merged.category},
        condition = ${merged.condition},
        description = ${merged.description},
        specs_line = ${merged.specsLine},
        storage = ${merged.storage},
        color = ${merged.color},
        battery_health = ${merged.batteryHealth},
        warranty_months = ${merged.warrantyMonths},
        price = ${merged.price},
        branch = ${merged.branch},
        min_price_filter = ${merged.minPriceFilter ?? null},
        max_price_filter = ${merged.maxPriceFilter ?? null},
        images = ${JSON.stringify(merged.images)}::jsonb,
        active = ${merged.active},
        updated_at = ${merged.updatedAt}
      WHERE id = ${id}
      RETURNING *
    `) as Record<string, unknown>[];
    return rows[0] ? mapProductRow(rows[0]) : null;
  }

  const store = readLocalStore();
  const idx = store.products.findIndex((p) => p.id === id);
  if (idx === -1) return null;
  store.products[idx] = merged;
  writeLocalStore(store);
  return merged;
}

export async function deleteProduct(id: string): Promise<boolean> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      DELETE FROM products WHERE id = ${id} RETURNING id
    `) as Record<string, unknown>[];
    return rows.length > 0;
  }
  const store = readLocalStore();
  const next = store.products.filter((p) => p.id !== id);
  if (next.length === store.products.length) return false;
  store.products = next;
  writeLocalStore(store);
  return true;
}

// Hero Slides
export async function getHeroSlides(onlyActive = false): Promise<HeroSlide[]> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = onlyActive
      ? await sql`SELECT * FROM hero_slides WHERE active = true ORDER BY sort_order ASC`
      : await sql`SELECT * FROM hero_slides ORDER BY sort_order ASC`;
    return (rows as Record<string, unknown>[]).map((r) => ({
      id: String(r.id),
      order: Number(r.sort_order),
      title: String(r.title),
      subtitle: String(r.subtitle),
      imageUrl: String(r.image_url),
      active: Boolean(r.active),
    }));
  }
  const sorted = [...readLocalStore().heroSlides].sort(
    (a, b) => a.order - b.order
  );
  return onlyActive ? sorted.filter((s) => s.active) : sorted;
}

export async function createHeroSlide(
  input: Omit<HeroSlide, "id">
): Promise<HeroSlide> {
  const id = generateId();
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    await sql`
      INSERT INTO hero_slides (id, sort_order, title, subtitle, image_url, active)
      VALUES (${id}, ${input.order}, ${input.title}, ${input.subtitle}, ${input.imageUrl}, ${input.active})
    `;
    return { ...input, id };
  }
  const store = readLocalStore();
  const slide: HeroSlide = { ...input, id };
  store.heroSlides.push(slide);
  writeLocalStore(store);
  return slide;
}

export async function updateHeroSlide(
  id: string,
  input: Partial<Omit<HeroSlide, "id">>
): Promise<HeroSlide | null> {
  const slides = await getHeroSlides(false);
  const existing = slides.find((s) => s.id === id);
  if (!existing) return null;
  const merged = { ...existing, ...input, id };

  const sql = getSql();
  if (sql) {
    await ensureSchema();
    await sql`
      UPDATE hero_slides SET
        sort_order = ${merged.order},
        title = ${merged.title},
        subtitle = ${merged.subtitle},
        image_url = ${merged.imageUrl},
        active = ${merged.active}
      WHERE id = ${id}
    `;
    return merged;
  }

  const store = readLocalStore();
  const idx = store.heroSlides.findIndex((s) => s.id === id);
  if (idx === -1) return null;
  store.heroSlides[idx] = merged;
  writeLocalStore(store);
  return merged;
}

export async function deleteHeroSlide(id: string): Promise<boolean> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      DELETE FROM hero_slides WHERE id = ${id} RETURNING id
    `) as Record<string, unknown>[];
    return rows.length > 0;
  }
  const store = readLocalStore();
  const next = store.heroSlides.filter((s) => s.id !== id);
  if (next.length === store.heroSlides.length) return false;
  store.heroSlides = next;
  writeLocalStore(store);
  return true;
}

// Reviews
export async function getReviews(onlyApproved = false): Promise<Review[]> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = onlyApproved
      ? await sql`SELECT * FROM reviews WHERE approved = true ORDER BY created_at DESC`
      : await sql`SELECT * FROM reviews ORDER BY created_at DESC`;
    return (rows as Record<string, unknown>[]).map((r) => ({
      id: String(r.id),
      customerName: String(r.customer_name),
      branch: String(r.branch),
      rating: Number(r.rating),
      comment: String(r.comment),
      approved: Boolean(r.approved),
      createdAt: new Date(String(r.created_at)).toISOString(),
    }));
  }
  const sorted = [...readLocalStore().reviews].sort(
    (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
  );
  return onlyApproved ? sorted.filter((r) => r.approved) : sorted;
}

export async function createReview(
  input: Omit<Review, "id" | "createdAt" | "approved">
): Promise<Review> {
  const id = generateId();
  const now = new Date().toISOString();
  const review: Review = {
    ...input,
    id,
    approved: false,
    createdAt: now,
  };

  const sql = getSql();
  if (sql) {
    await ensureSchema();
    await sql`
      INSERT INTO reviews (id, customer_name, branch, rating, comment, approved, created_at)
      VALUES (${id}, ${review.customerName}, ${review.branch}, ${review.rating}, ${review.comment}, false, ${now})
    `;
    return review;
  }

  const store = readLocalStore();
  store.reviews.unshift(review);
  writeLocalStore(store);
  return review;
}

export async function updateReview(
  id: string,
  input: Partial<Omit<Review, "id" | "createdAt">>
): Promise<Review | null> {
  const all = await getReviews(false);
  const existing = all.find((r) => r.id === id);
  if (!existing) return null;
  const merged = { ...existing, ...input, id };

  const sql = getSql();
  if (sql) {
    await ensureSchema();
    await sql`
      UPDATE reviews SET
        customer_name = ${merged.customerName},
        branch = ${merged.branch},
        rating = ${merged.rating},
        comment = ${merged.comment},
        approved = ${merged.approved}
      WHERE id = ${id}
    `;
    return merged;
  }

  const store = readLocalStore();
  const idx = store.reviews.findIndex((r) => r.id === id);
  if (idx === -1) return null;
  store.reviews[idx] = merged;
  writeLocalStore(store);
  return merged;
}

export async function deleteReview(id: string): Promise<boolean> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      DELETE FROM reviews WHERE id = ${id} RETURNING id
    `) as Record<string, unknown>[];
    return rows.length > 0;
  }
  const store = readLocalStore();
  const next = store.reviews.filter((r) => r.id !== id);
  if (next.length === store.reviews.length) return false;
  store.reviews = next;
  writeLocalStore(store);
  return true;
}

// Statistics
export async function getStatistics(): Promise<Statistic[]> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      SELECT * FROM statistics ORDER BY sort_order ASC
    `) as Record<string, unknown>[];
    return rows.map((r) => ({
      id: String(r.id),
      label: String(r.label),
      value: String(r.value),
      order: Number(r.sort_order),
    }));
  }
  return [...readLocalStore().statistics].sort((a, b) => a.order - b.order);
}

export async function createStatistic(
  input: Omit<Statistic, "id">
): Promise<Statistic> {
  const id = generateId();
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    await sql`
      INSERT INTO statistics (id, label, value, sort_order)
      VALUES (${id}, ${input.label}, ${input.value}, ${input.order})
    `;
    return { ...input, id };
  }
  const store = readLocalStore();
  const stat: Statistic = { ...input, id };
  store.statistics.push(stat);
  writeLocalStore(store);
  return stat;
}

export async function updateStatistic(
  id: string,
  input: Partial<Omit<Statistic, "id">>
): Promise<Statistic | null> {
  const all = await getStatistics();
  const existing = all.find((s) => s.id === id);
  if (!existing) return null;
  const merged = { ...existing, ...input, id };

  const sql = getSql();
  if (sql) {
    await ensureSchema();
    await sql`
      UPDATE statistics SET
        label = ${merged.label},
        value = ${merged.value},
        sort_order = ${merged.order}
      WHERE id = ${id}
    `;
    return merged;
  }

  const store = readLocalStore();
  const idx = store.statistics.findIndex((s) => s.id === id);
  if (idx === -1) return null;
  store.statistics[idx] = merged;
  writeLocalStore(store);
  return merged;
}

export async function deleteStatistic(id: string): Promise<boolean> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      DELETE FROM statistics WHERE id = ${id} RETURNING id
    `) as Record<string, unknown>[];
    return rows.length > 0;
  }
  const store = readLocalStore();
  const next = store.statistics.filter((s) => s.id !== id);
  if (next.length === store.statistics.length) return false;
  store.statistics = next;
  writeLocalStore(store);
  return true;
}

// Site Settings
export async function getSiteSettings(): Promise<SiteSettings> {
  const sql = getSql();
  if (sql) {
    await ensureSchema();
    const rows = (await sql`
      SELECT data FROM site_settings WHERE id = 1 LIMIT 1
    `) as { data: Partial<SiteSettings> }[];
    return {
      ...DEFAULT_DATA.siteSettings,
      ...(rows[0]?.data ?? {}),
    };
  }
  return readLocalStore().siteSettings;
}

export async function updateSiteSettings(
  input: Partial<SiteSettings>
): Promise<SiteSettings> {
  const current = await getSiteSettings();
  const merged = { ...current, ...input };

  const sql = getSql();
  if (sql) {
    await ensureSchema();
    await sql`
      INSERT INTO site_settings (id, data)
      VALUES (1, ${JSON.stringify(merged)}::jsonb)
      ON CONFLICT (id) DO UPDATE SET data = EXCLUDED.data
    `;
    return merged;
  }

  const store = readLocalStore();
  store.siteSettings = merged;
  writeLocalStore(store);
  return merged;
}
