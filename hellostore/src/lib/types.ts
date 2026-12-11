export type ProductCategory =
  | "iphone"
  | "ipad"
  | "macbook"
  | "airpods"
  | "apple-watch"
  | "accessories";

export type ProductCondition = "new" | "used";

export type BranchName =
  | "All Branches"
  | "Kochi"
  | "Kondotty"
  | "Palakkad"
  | "Perinthalmanna"
  | "Tirur";

export interface Product {
  id: string;
  modelName: string;
  category: ProductCategory;
  condition: ProductCondition;
  description: string;
  specsLine: string;
  storage: string;
  color: string;
  batteryHealth: string;
  warrantyMonths: number;
  price: number;
  branch: BranchName;
  minPriceFilter?: number;
  maxPriceFilter?: number;
  images: string[];
  active: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface HeroSlide {
  id: string;
  order: number;
  title: string;
  subtitle: string;
  imageUrl: string;
  active: boolean;
}

export interface Review {
  id: string;
  customerName: string;
  branch: string;
  rating: number;
  comment: string;
  approved: boolean;
  createdAt: string;
}

export interface Statistic {
  id: string;
  label: string;
  value: string;
  order: number;
}

export interface SiteSettings {
  siteName: string;
  siteTagline: string;
  whatsappNumber: string;
  defaultWhatsappMessage: string;
  heroOverline: string;
  heroTitle: string;
  heroTitleMuted: string;
  heroSubtitle: string;
  productsOverline: string;
  productsTitle: string;
  reviewsOverline: string;
  reviewsTitle: string;
  statsOverline: string;
  statsTitle: string;
}

export interface StoreData {
  products: Product[];
  heroSlides: HeroSlide[];
  reviews: Review[];
  statistics: Statistic[];
  siteSettings: SiteSettings;
}

export interface BranchInfo {
  number: string;
  name: Exclude<BranchName, "All Branches">;
  address: string;
  hours: string;
  phone: string;
  whatsapp: string;
  mapsUrl: string;
}
