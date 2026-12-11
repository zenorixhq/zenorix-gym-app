import fs from "fs";
import path from "path";
import crypto from "crypto";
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

let memoryStore: StoreData | null = null;

function readStore(): StoreData {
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
    // Fallback to default in-memory data
  }

  memoryStore = structuredClone(DEFAULT_DATA);
  writeStore(memoryStore);
  return memoryStore;
}

function writeStore(data: StoreData): void {
  memoryStore = data;
  try {
    if (!fs.existsSync(DATA_DIR)) {
      fs.mkdirSync(DATA_DIR, { recursive: true });
    }
    fs.writeFileSync(DATA_FILE, JSON.stringify(data, null, 2), "utf8");
  } catch {
    // Read-only filesystem (e.g. serverless), keep in memory
  }
}

export function generateId(): string {
  return crypto.randomBytes(8).toString("hex");
}

// Products
export function getProducts(onlyActive = false): Product[] {
  const store = readStore();
  const list = [...store.products].sort(
    (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
  );
  return onlyActive ? list.filter((p) => p.active) : list;
}

export function getProductById(id: string): Product | undefined {
  return readStore().products.find((p) => p.id === id);
}

export function createProduct(
  input: Omit<Product, "id" | "createdAt" | "updatedAt">
): Product {
  const store = readStore();
  const now = new Date().toISOString();
  const product: Product = {
    ...input,
    id: generateId(),
    createdAt: now,
    updatedAt: now,
  };
  store.products.unshift(product);
  writeStore(store);
  return product;
}

export function updateProduct(
  id: string,
  input: Partial<Omit<Product, "id" | "createdAt">>
): Product | null {
  const store = readStore();
  const index = store.products.findIndex((p) => p.id === id);
  if (index === -1) return null;
  const updated: Product = {
    ...store.products[index],
    ...input,
    id,
    updatedAt: new Date().toISOString(),
  };
  store.products[index] = updated;
  writeStore(store);
  return updated;
}

export function deleteProduct(id: string): boolean {
  const store = readStore();
  const next = store.products.filter((p) => p.id !== id);
  if (next.length === store.products.length) return false;
  store.products = next;
  writeStore(store);
  return true;
}

// Hero Slides
export function getHeroSlides(onlyActive = false): HeroSlide[] {
  const store = readStore();
  const sorted = [...store.heroSlides].sort((a, b) => a.order - b.order);
  return onlyActive ? sorted.filter((s) => s.active) : sorted;
}

export function createHeroSlide(input: Omit<HeroSlide, "id">): HeroSlide {
  const store = readStore();
  const slide: HeroSlide = { ...input, id: generateId() };
  store.heroSlides.push(slide);
  writeStore(store);
  return slide;
}

export function updateHeroSlide(
  id: string,
  input: Partial<Omit<HeroSlide, "id">>
): HeroSlide | null {
  const store = readStore();
  const idx = store.heroSlides.findIndex((s) => s.id === id);
  if (idx === -1) return null;
  store.heroSlides[idx] = { ...store.heroSlides[idx], ...input, id };
  writeStore(store);
  return store.heroSlides[idx];
}

export function deleteHeroSlide(id: string): boolean {
  const store = readStore();
  const next = store.heroSlides.filter((s) => s.id !== id);
  if (next.length === store.heroSlides.length) return false;
  store.heroSlides = next;
  writeStore(store);
  return true;
}

// Reviews
export function getReviews(onlyApproved = false): Review[] {
  const store = readStore();
  const sorted = [...store.reviews].sort(
    (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
  );
  return onlyApproved ? sorted.filter((r) => r.approved) : sorted;
}

export function createReview(
  input: Omit<Review, "id" | "createdAt" | "approved">
): Review {
  const store = readStore();
  const review: Review = {
    ...input,
    id: generateId(),
    approved: false,
    createdAt: new Date().toISOString(),
  };
  store.reviews.unshift(review);
  writeStore(store);
  return review;
}

export function updateReview(
  id: string,
  input: Partial<Omit<Review, "id" | "createdAt">>
): Review | null {
  const store = readStore();
  const idx = store.reviews.findIndex((r) => r.id === id);
  if (idx === -1) return null;
  store.reviews[idx] = { ...store.reviews[idx], ...input, id };
  writeStore(store);
  return store.reviews[idx];
}

export function deleteReview(id: string): boolean {
  const store = readStore();
  const next = store.reviews.filter((r) => r.id !== id);
  if (next.length === store.reviews.length) return false;
  store.reviews = next;
  writeStore(store);
  return true;
}

// Statistics
export function getStatistics(): Statistic[] {
  return [...readStore().statistics].sort((a, b) => a.order - b.order);
}

export function createStatistic(input: Omit<Statistic, "id">): Statistic {
  const store = readStore();
  const stat: Statistic = { ...input, id: generateId() };
  store.statistics.push(stat);
  writeStore(store);
  return stat;
}

export function updateStatistic(
  id: string,
  input: Partial<Omit<Statistic, "id">>
): Statistic | null {
  const store = readStore();
  const idx = store.statistics.findIndex((s) => s.id === id);
  if (idx === -1) return null;
  store.statistics[idx] = { ...store.statistics[idx], ...input, id };
  writeStore(store);
  return store.statistics[idx];
}

export function deleteStatistic(id: string): boolean {
  const store = readStore();
  const next = store.statistics.filter((s) => s.id !== id);
  if (next.length === store.statistics.length) return false;
  store.statistics = next;
  writeStore(store);
  return true;
}

// Site Settings
export function getSiteSettings(): SiteSettings {
  return readStore().siteSettings;
}

export function updateSiteSettings(
  input: Partial<SiteSettings>
): SiteSettings {
  const store = readStore();
  store.siteSettings = { ...store.siteSettings, ...input };
  writeStore(store);
  return store.siteSettings;
}
