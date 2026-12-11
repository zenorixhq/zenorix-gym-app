import { BranchInfo, BranchName, ProductCategory } from "./types";

export const CATEGORIES: { value: ProductCategory; label: string }[] = [
  { value: "iphone", label: "iPhone" },
  { value: "ipad", label: "iPad" },
  { value: "macbook", label: "MacBook" },
  { value: "airpods", label: "AirPods" },
  { value: "apple-watch", label: "Apple Watch" },
  { value: "accessories", label: "Accessories" },
];

export const STORAGE_OPTIONS = ["64GB", "128GB", "256GB", "512GB", "1TB"];

export const BRANCH_NAMES: BranchName[] = [
  "All Branches",
  "Kochi",
  "Kondotty",
  "Palakkad",
  "Perinthalmanna",
  "Tirur",
];

export const BRANCHES: BranchInfo[] = [
  {
    number: "01",
    name: "Kochi",
    address: "MG Road, Near Metro Station, Ernakulam, Kochi, Kerala 682016",
    hours: "Mon–Sat: 10:00 AM – 8:00 PM • Sun: 11:00 AM – 6:00 PM",
    phone: "+91 8089 833 933",
    whatsapp: "918089833933",
    mapsUrl: "https://maps.google.com/?q=Hello+Store+Kochi+Kerala",
  },
  {
    number: "02",
    name: "Kondotty",
    address: "Main Road, Near Bus Stand, Kondotty, Malappuram, Kerala 673638",
    hours: "Mon–Sat: 10:00 AM – 8:00 PM • Sun: 11:00 AM – 6:00 PM",
    phone: "+91 9656 676 777",
    whatsapp: "919656676777",
    mapsUrl: "https://maps.google.com/?q=Hello+Store+Kondotty+Kerala",
  },
  {
    number: "03",
    name: "Palakkad",
    address: "English Church Road, Near Town Hall, Palakkad, Kerala 678001",
    hours: "Mon–Sat: 10:00 AM – 8:00 PM • Sun: 11:00 AM – 6:00 PM",
    phone: "+91 9048 066 055",
    whatsapp: "919048066055",
    mapsUrl: "https://maps.google.com/?q=Hello+Store+Palakkad+Kerala",
  },
  {
    number: "04",
    name: "Perinthalmanna",
    address: "Calicut Road, Opp. Municipal Complex, Perinthalmanna, Kerala 679322",
    hours: "Mon–Sat: 10:00 AM – 8:00 PM • Sun: 11:00 AM – 6:00 PM",
    phone: "+91 9562 676 777",
    whatsapp: "919562676777",
    mapsUrl: "https://maps.google.com/?q=Hello+Store+Perinthalmanna+Kerala",
  },
  {
    number: "05",
    name: "Tirur",
    address: "Thazhepalam, Near Railway Station Road, Tirur, Kerala 676101",
    hours: "Mon–Sat: 10:00 AM – 7:30 PM • Sun: 11:00 AM – 5:30 PM",
    phone: "+91 9061 070 788",
    whatsapp: "919061070788",
    mapsUrl: "https://maps.google.com/?q=Hello+Store+Tirur+Kerala",
  },
];

export function formatINR(amount: number): string {
  return `₹${amount.toLocaleString("en-IN")}`;
}

export function buildWhatsappUrl(
  phoneOrDefault: string,
  message: string
): string {
  const digits = phoneOrDefault.replace(/[^0-9]/g, "");
  const normalized =
    digits.length === 10 ? `91${digits}` : digits || "918089833933";
  return `https://wa.me/${normalized}?text=${encodeURIComponent(message)}`;
}

export function getBranchWhatsapp(branchName: string, fallback: string): string {
  const found = BRANCHES.find(
    (b) => b.name.toLowerCase() === branchName.toLowerCase()
  );
  return found ? found.whatsapp : fallback;
}
