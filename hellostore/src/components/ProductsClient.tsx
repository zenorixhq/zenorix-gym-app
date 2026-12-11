"use client";

import React, { useMemo, useState } from "react";
import { useSearchParams } from "next/navigation";
import { SlidersHorizontal, X } from "lucide-react";
import { Product, ProductCategory, ProductCondition } from "@/lib/types";
import {
  BRANCH_NAMES,
  CATEGORIES,
  STORAGE_OPTIONS,
} from "@/lib/constants";
import { ProductCard } from "./ProductCard";

interface ProductsClientProps {
  products: Product[];
  whatsappNumber: string;
}

export function ProductsClient({
  products,
  whatsappNumber,
}: ProductsClientProps) {
  const searchParams = useSearchParams();
  const initialCategory = searchParams.get("category") || "";
  const initialCondition = searchParams.get("condition") || "";

  const [selectedBranch, setSelectedBranch] = useState<string>("All Branches");
  const [selectedCategory, setSelectedCategory] =
    useState<string>(initialCategory);
  const [selectedConditions, setSelectedConditions] = useState<
    ProductCondition[]
  >(
    initialCondition === "new" || initialCondition === "used"
      ? [initialCondition]
      : initialCondition === "pre-owned"
      ? ["used"]
      : []
  );
  const [selectedStorages, setSelectedStorages] = useState<string[]>([]);
  const [minPriceInput, setMinPriceInput] = useState("");
  const [maxPriceInput, setMaxPriceInput] = useState("");
  const [appliedMinPrice, setAppliedMinPrice] = useState<number | null>(null);
  const [appliedMaxPrice, setAppliedMaxPrice] = useState<number | null>(null);
  const [mobileFiltersOpen, setMobileFiltersOpen] = useState(false);

  function toggleCondition(cond: ProductCondition) {
    setSelectedConditions((prev) =>
      prev.includes(cond) ? prev.filter((c) => c !== cond) : [...prev, cond]
    );
  }

  function toggleStorage(storage: string) {
    setSelectedStorages((prev) =>
      prev.includes(storage)
        ? prev.filter((s) => s !== storage)
        : [...prev, storage]
    );
  }

  function applyPriceFilter() {
    setAppliedMinPrice(minPriceInput ? Number(minPriceInput) : null);
    setAppliedMaxPrice(maxPriceInput ? Number(maxPriceInput) : null);
  }

  function clearFilters() {
    setSelectedBranch("All Branches");
    setSelectedCategory("");
    setSelectedConditions([]);
    setSelectedStorages([]);
    setMinPriceInput("");
    setMaxPriceInput("");
    setAppliedMinPrice(null);
    setAppliedMaxPrice(null);
  }

  const filtered = useMemo(() => {
    return products.filter((p) => {
      if (
        selectedBranch !== "All Branches" &&
        p.branch !== "All Branches" &&
        p.branch.toLowerCase() !== selectedBranch.toLowerCase()
      ) {
        return false;
      }
      if (
        selectedCategory &&
        p.category !== (selectedCategory as ProductCategory)
      ) {
        return false;
      }
      if (
        selectedConditions.length > 0 &&
        !selectedConditions.includes(p.condition)
      ) {
        return false;
      }
      if (selectedStorages.length > 0) {
        const normalizedProductStorage = p.storage
          .replace(/\s+/g, "")
          .toUpperCase();
        const matchesStorage = selectedStorages.some(
          (s) => s.replace(/\s+/g, "").toUpperCase() === normalizedProductStorage
        );
        if (!matchesStorage) return false;
      }
      if (appliedMinPrice !== null && p.price < appliedMinPrice) return false;
      if (appliedMaxPrice !== null && p.price > appliedMaxPrice) return false;
      return true;
    });
  }, [
    products,
    selectedBranch,
    selectedCategory,
    selectedConditions,
    selectedStorages,
    appliedMinPrice,
    appliedMaxPrice,
  ]);

  const filterSidebar = (
    <div className="space-y-8 rounded-2xl border border-[#e8e4dc] bg-white p-6">
      {/* Category */}
      <div>
        <div className="mb-3 flex items-center justify-between">
          <h3 className="text-xs font-semibold uppercase tracking-[0.16em] text-[#1a1a1a]">
            Category
          </h3>
          {selectedCategory && (
            <button
              type="button"
              onClick={() => setSelectedCategory("")}
              className="text-xs text-[#8b7355] hover:underline"
            >
              Reset
            </button>
          )}
        </div>
        <div className="space-y-2">
          {CATEGORIES.map((cat) => (
            <label
              key={cat.value}
              className="flex cursor-pointer items-center gap-2.5 text-sm text-[#1a1a1a]"
            >
              <input
                type="radio"
                name="category"
                checked={selectedCategory === cat.value}
                onChange={() => setSelectedCategory(cat.value)}
                className="accent-[#8b7355]"
              />
              <span>{cat.label}</span>
            </label>
          ))}
        </div>
      </div>

      {/* Price Range */}
      <div className="border-t border-[#e8e4dc] pt-6">
        <h3 className="mb-3 text-xs font-semibold uppercase tracking-[0.16em] text-[#1a1a1a]">
          Price Range
        </h3>
        <div className="grid grid-cols-2 gap-2.5">
          <input
            type="number"
            placeholder="Min"
            value={minPriceInput}
            onChange={(e) => setMinPriceInput(e.target.value)}
            className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3 py-2 text-sm outline-none focus:border-[#8b7355]"
          />
          <input
            type="number"
            placeholder="Max"
            value={maxPriceInput}
            onChange={(e) => setMaxPriceInput(e.target.value)}
            className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3 py-2 text-sm outline-none focus:border-[#8b7355]"
          />
        </div>
        <button
          type="button"
          onClick={applyPriceFilter}
          className="mt-3 w-full rounded-full bg-[#141210] py-2 text-xs font-semibold text-white transition-colors hover:bg-[#8b7355]"
        >
          Apply Price
        </button>
      </div>

      {/* Condition */}
      <div className="border-t border-[#e8e4dc] pt-6">
        <h3 className="mb-3 text-xs font-semibold uppercase tracking-[0.16em] text-[#1a1a1a]">
          Condition
        </h3>
        <div className="space-y-2">
          {[
            { value: "new" as const, label: "New" },
            { value: "used" as const, label: "Used" },
          ].map((cond) => (
            <label
              key={cond.value}
              className="flex cursor-pointer items-center gap-2.5 text-sm text-[#1a1a1a]"
            >
              <input
                type="checkbox"
                checked={selectedConditions.includes(cond.value)}
                onChange={() => toggleCondition(cond.value)}
                className="accent-[#8b7355]"
              />
              <span>{cond.label}</span>
            </label>
          ))}
        </div>
      </div>

      {/* Storage */}
      <div className="border-t border-[#e8e4dc] pt-6">
        <h3 className="mb-3 text-xs font-semibold uppercase tracking-[0.16em] text-[#1a1a1a]">
          Storage
        </h3>
        <div className="space-y-2">
          {STORAGE_OPTIONS.map((storage) => (
            <label
              key={storage}
              className="flex cursor-pointer items-center gap-2.5 text-sm text-[#1a1a1a]"
            >
              <input
                type="checkbox"
                checked={selectedStorages.includes(storage)}
                onChange={() => toggleStorage(storage)}
                className="accent-[#8b7355]"
              />
              <span>{storage}</span>
            </label>
          ))}
        </div>
      </div>

      <button
        type="button"
        onClick={clearFilters}
        className="w-full rounded-full border border-[#e8e4dc] py-2 text-xs font-semibold text-[#6b6866] transition-colors hover:border-[#1a1a1a] hover:text-[#1a1a1a]"
      >
        Clear All Filters
      </button>
    </div>
  );

  return (
    <div className="mx-auto max-w-7xl px-4 py-12 sm:px-6 lg:px-8">
      {/* Header */}
      <div className="border-b border-[#e8e4dc] pb-8">
        <p className="text-[11px] font-semibold uppercase tracking-[0.22em] text-[#8b7355]">
          HELLO STORE
        </p>
        <div className="mt-2 flex flex-wrap items-end justify-between gap-4">
          <h1 className="font-display text-4xl font-semibold tracking-tight text-[#1a1a1a] sm:text-5xl">
            Our Collection.
          </h1>
          <button
            type="button"
            onClick={() => setMobileFiltersOpen((v) => !v)}
            className="inline-flex items-center gap-2 rounded-full border border-[#e8e4dc] bg-white px-4 py-2 text-xs font-semibold text-[#1a1a1a] lg:hidden"
          >
            <SlidersHorizontal className="h-3.5 w-3.5" />
            Filters
          </button>
        </div>

        {/* Branch Pills */}
        <div className="mt-6 flex flex-wrap gap-2">
          {BRANCH_NAMES.map((branch) => {
            const active = selectedBranch === branch;
            return (
              <button
                key={branch}
                type="button"
                onClick={() => setSelectedBranch(branch)}
                className={`rounded-full px-4 py-2 text-xs font-medium transition-colors ${
                  active
                    ? "bg-[#141210] text-white"
                    : "border border-[#e8e4dc] bg-white text-[#6b6866] hover:border-[#8b7355] hover:text-[#1a1a1a]"
                }`}
              >
                {branch}
              </button>
            );
          })}
        </div>
      </div>

      {/* Main Content */}
      <div className="mt-10 grid grid-cols-1 gap-8 lg:grid-cols-12">
        {/* Desktop Sidebar */}
        <aside className="hidden lg:col-span-3 lg:block">{filterSidebar}</aside>

        {/* Mobile Filter Drawer */}
        {mobileFiltersOpen && (
          <div className="lg:hidden">
            <div className="mb-4 flex items-center justify-between">
              <span className="text-sm font-semibold">Filter Devices</span>
              <button
                type="button"
                onClick={() => setMobileFiltersOpen(false)}
                className="rounded-lg p-1.5 text-[#6b6866]"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
            {filterSidebar}
          </div>
        )}

        {/* Product Grid */}
        <div className="lg:col-span-9">
          <div className="mb-5 flex items-center justify-between text-xs text-[#6b6866]">
            <span>
              Showing {filtered.length} device{filtered.length === 1 ? "" : "s"}
            </span>
          </div>

          {filtered.length === 0 ? (
            <div className="rounded-2xl border border-[#e8e4dc] bg-white p-14 text-center">
              <p className="text-sm text-[#6b6866]">
                No devices match your current filters.
              </p>
              <button
                type="button"
                onClick={clearFilters}
                className="mt-4 rounded-full bg-[#8b7355] px-5 py-2 text-xs font-semibold text-white"
              >
                Reset Filters
              </button>
            </div>
          ) : (
            <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 xl:grid-cols-3">
              {filtered.map((product) => (
                <ProductCard
                  key={product.id}
                  product={product}
                  whatsappNumber={whatsappNumber}
                  showEnquireButton
                />
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
