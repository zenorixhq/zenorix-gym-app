"use client";

import React, { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft, Plus, Trash2, Upload } from "lucide-react";
import {
  BranchName,
  Product,
  ProductCategory,
  ProductCondition,
} from "@/lib/types";
import { BRANCH_NAMES, CATEGORIES } from "@/lib/constants";

interface ProductFormProps {
  initial?: Product;
}

export function ProductForm({ initial }: ProductFormProps) {
  const router = useRouter();
  const isEdit = Boolean(initial);

  const [modelName, setModelName] = useState(initial?.modelName || "");
  const [category, setCategory] = useState<ProductCategory>(
    initial?.category || "iphone"
  );
  const [condition, setCondition] = useState<ProductCondition>(
    initial?.condition || "used"
  );
  const [description, setDescription] = useState(initial?.description || "");
  const [specsLine, setSpecsLine] = useState(initial?.specsLine || "");
  const [storage, setStorage] = useState(initial?.storage || "");
  const [color, setColor] = useState(initial?.color || "");
  const [batteryHealth, setBatteryHealth] = useState(
    initial?.batteryHealth || ""
  );
  const [warrantyMonths, setWarrantyMonths] = useState(
    String(initial?.warrantyMonths ?? 24)
  );
  const [price, setPrice] = useState(
    initial?.price !== undefined ? String(initial.price) : ""
  );
  const [branch, setBranch] = useState<BranchName>(initial?.branch || "Kochi");
  const [minPriceFilter, setMinPriceFilter] = useState(
    initial?.minPriceFilter ? String(initial.minPriceFilter) : ""
  );
  const [maxPriceFilter, setMaxPriceFilter] = useState(
    initial?.maxPriceFilter ? String(initial.maxPriceFilter) : ""
  );
  const [images, setImages] = useState<string[]>(initial?.images || []);
  const [urlInput, setUrlInput] = useState("");
  const [active, setActive] = useState(initial?.active ?? true);

  const [uploading, setUploading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");

  async function handleFileUpload(e: React.ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploading(true);
    try {
      const fd = new FormData();
      fd.append("file", file);
      const res = await fetch("/api/upload", { method: "POST", body: fd });
      if (!res.ok) throw new Error("Upload failed");
      const data = await res.json();
      if (data.url) {
        setImages((prev) => [...prev, data.url]);
      }
    } catch {
      setError("Failed to upload image");
    } finally {
      setUploading(false);
      e.target.value = "";
    }
  }

  function handleAddUrl() {
    const trimmed = urlInput.trim();
    if (!trimmed) return;
    setImages((prev) => [...prev, trimmed]);
    setUrlInput("");
  }

  function handleRemoveImage(idx: number) {
    setImages((prev) => prev.filter((_, i) => i !== idx));
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError("");
    setSaving(true);
    try {
      const payload = {
        modelName,
        category,
        condition,
        description,
        specsLine,
        storage,
        color,
        batteryHealth,
        warrantyMonths: Number(warrantyMonths || 0),
        price: Number(price),
        branch,
        minPriceFilter: minPriceFilter ? Number(minPriceFilter) : undefined,
        maxPriceFilter: maxPriceFilter ? Number(maxPriceFilter) : undefined,
        images,
        active,
      };

      const res = await fetch(
        isEdit ? `/api/products/${initial!.id}` : "/api/products",
        {
          method: isEdit ? "PATCH" : "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(payload),
        }
      );

      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error || "Failed to save product");
      }

      router.push("/admin/products");
      router.refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to save product");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="mx-auto max-w-4xl space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <Link
            href="/admin/products"
            className="inline-flex items-center gap-1.5 text-xs font-medium text-[#6b6866] hover:text-[#1a1a1a]"
          >
            <ArrowLeft className="h-3.5 w-3.5" />
            Back to products
          </Link>
          <h1 className="mt-2 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a]">
            {isEdit ? "Edit Product" : "Add Product"}
          </h1>
        </div>
      </div>

      <form onSubmit={handleSubmit} className="space-y-6">
        {/* Basic Info */}
        <section className="rounded-2xl border border-[#e8e4dc] bg-white p-6 space-y-5">
          <h2 className="text-xs font-semibold uppercase tracking-[0.18em] text-[#8b7355]">
            Basic Info
          </h2>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
            <div className="sm:col-span-3">
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                MODEL NAME *
              </label>
              <input
                type="text"
                required
                value={modelName}
                onChange={(e) => setModelName(e.target.value)}
                placeholder="e.g. IPHONE 15 PRO"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-4 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                CATEGORY
              </label>
              <select
                value={category}
                onChange={(e) =>
                  setCategory(e.target.value as ProductCategory)
                }
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              >
                {CATEGORIES.map((c) => (
                  <option key={c.value} value={c.value}>
                    {c.label}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                CONDITION
              </label>
              <select
                value={condition}
                onChange={(e) =>
                  setCondition(e.target.value as ProductCondition)
                }
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              >
                <option value="new">New</option>
                <option value="used">Used</option>
              </select>
            </div>

            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                SPECS / FEATURES LINE
              </label>
              <input
                type="text"
                value={specsLine}
                onChange={(e) => setSpecsLine(e.target.value)}
                placeholder="256 GB · BLACK TITANIUM · 100 BH"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-4 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>

            <div className="sm:col-span-3">
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                DESCRIPTION
              </label>
              <textarea
                rows={3}
                value={description}
                onChange={(e) => setDescription(e.target.value)}
                placeholder="Full device details, checking warranty, box/accessories info..."
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-4 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
          </div>
        </section>

        {/* Specs & Details */}
        <section className="rounded-2xl border border-[#e8e4dc] bg-white p-6 space-y-5">
          <h2 className="text-xs font-semibold uppercase tracking-[0.18em] text-[#8b7355]">
            Specs & Details
          </h2>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                STORAGE
              </label>
              <input
                type="text"
                value={storage}
                onChange={(e) => setStorage(e.target.value)}
                placeholder="256 GB"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                COLOR
              </label>
              <input
                type="text"
                value={color}
                onChange={(e) => setColor(e.target.value)}
                placeholder="BLACK TITANIUM"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                BATTERY HEALTH
              </label>
              <input
                type="text"
                value={batteryHealth}
                onChange={(e) => setBatteryHealth(e.target.value)}
                placeholder="100 BH"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                WARRANTY (months)
              </label>
              <input
                type="number"
                value={warrantyMonths}
                onChange={(e) => setWarrantyMonths(e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
          </div>
        </section>

        {/* Pricing & Location */}
        <section className="rounded-2xl border border-[#e8e4dc] bg-white p-6 space-y-5">
          <h2 className="text-xs font-semibold uppercase tracking-[0.18em] text-[#8b7355]">
            Pricing & Location
          </h2>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                PRICE (₹) *
              </label>
              <input
                type="number"
                required
                value={price}
                onChange={(e) => setPrice(e.target.value)}
                placeholder="71999"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                BRANCH
              </label>
              <select
                value={branch}
                onChange={(e) => setBranch(e.target.value as BranchName)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              >
                {BRANCH_NAMES.map((b) => (
                  <option key={b} value={b}>
                    {b}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                MIN PRICE (filter)
              </label>
              <input
                type="number"
                value={minPriceFilter}
                onChange={(e) => setMinPriceFilter(e.target.value)}
                placeholder="Optional"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                MAX PRICE (filter)
              </label>
              <input
                type="number"
                value={maxPriceFilter}
                onChange={(e) => setMaxPriceFilter(e.target.value)}
                placeholder="Optional"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
          </div>
        </section>

        {/* Images */}
        <section className="rounded-2xl border border-[#e8e4dc] bg-white p-6 space-y-5">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h2 className="text-xs font-semibold uppercase tracking-[0.18em] text-[#8b7355]">
              Images
            </h2>
            <span className="text-xs text-[#9a9896]">
              First image is used as featured image
            </span>
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <label className="inline-flex cursor-pointer items-center gap-2 rounded-full bg-[#141210] px-4 py-2 text-xs font-semibold text-white transition-colors hover:bg-[#8b7355]">
              <Upload className="h-3.5 w-3.5" />
              {uploading ? "Uploading..." : "Upload image"}
              <input
                type="file"
                accept="image/*"
                onChange={handleFileUpload}
                className="hidden"
              />
            </label>

            <div className="flex flex-1 items-center gap-2">
              <input
                type="url"
                value={urlInput}
                onChange={(e) => setUrlInput(e.target.value)}
                placeholder="Or paste image URL..."
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2 text-sm outline-none focus:border-[#8b7355]"
              />
              <button
                type="button"
                onClick={handleAddUrl}
                className="inline-flex items-center gap-1 rounded-full border border-[#e8e4dc] bg-white px-4 py-2 text-xs font-semibold text-[#1a1a1a] hover:border-[#8b7355]"
              >
                <Plus className="h-3.5 w-3.5" />
                Add URL
              </button>
            </div>
          </div>

          {images.length > 0 && (
            <div className="grid grid-cols-2 gap-4 sm:grid-cols-4">
              {images.map((img, idx) => (
                <div
                  key={idx}
                  className="group relative overflow-hidden rounded-xl border border-[#e8e4dc] bg-[#f7f5f1]"
                >
                  <img
                    src={img}
                    alt={`Product ${idx + 1}`}
                    className="aspect-square w-full object-cover"
                  />
                  <button
                    type="button"
                    onClick={() => handleRemoveImage(idx)}
                    className="absolute right-2 top-2 rounded-full bg-black/70 p-1.5 text-white opacity-90 hover:bg-red-600"
                    aria-label="Remove image"
                  >
                    <Trash2 className="h-3.5 w-3.5" />
                  </button>
                </div>
              ))}
            </div>
          )}
        </section>

        {/* Visibility */}
        <section className="rounded-2xl border border-[#e8e4dc] bg-white p-6">
          <label className="flex cursor-pointer items-center gap-3 text-sm font-medium text-[#1a1a1a]">
            <input
              type="checkbox"
              checked={active}
              onChange={(e) => setActive(e.target.checked)}
              className="h-4 w-4 accent-[#8b7355]"
            />
            <span>Active (shows on website)</span>
          </label>
        </section>

        {error && (
          <p className="rounded-xl bg-red-50 px-4 py-3 text-xs font-medium text-red-700">
            {error}
          </p>
        )}

        <div className="flex items-center justify-end gap-3">
          <Link
            href="/admin/products"
            className="rounded-full border border-[#e8e4dc] bg-white px-6 py-3 text-xs font-semibold text-[#6b6866] hover:text-[#1a1a1a]"
          >
            Cancel
          </Link>
          <button
            type="submit"
            disabled={saving}
            className="rounded-full bg-[#8b7355] px-7 py-3 text-xs font-semibold text-white transition-colors hover:bg-[#6d5942] disabled:opacity-60"
          >
            {saving
              ? "Saving..."
              : isEdit
              ? "Save Changes"
              : "Create Product"}
          </button>
        </div>
      </form>
    </div>
  );
}
