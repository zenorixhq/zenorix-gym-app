"use client";

import React, { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { Product } from "@/lib/types";
import { formatINR } from "@/lib/constants";

export function AdminRecentProducts({
  initialProducts,
}: {
  initialProducts: Product[];
}) {
  const router = useRouter();
  const [products, setProducts] = useState(initialProducts);

  async function handleDelete(id: string) {
    if (!confirm("Delete this product?")) return;
    const res = await fetch(`/api/products/${id}`, { method: "DELETE" });
    if (res.ok) {
      setProducts((prev) => prev.filter((p) => p.id !== id));
      router.refresh();
    }
  }

  if (products.length === 0) {
    return (
      <div className="rounded-2xl border border-[#e8e4dc] bg-white p-8 text-center text-sm text-[#6b6866]">
        No products yet. Click &ldquo;+ Add Product&rdquo; to create your first
        listing.
      </div>
    );
  }

  return (
    <div className="divide-y divide-[#e8e4dc] overflow-hidden rounded-2xl border border-[#e8e4dc] bg-white">
      {products.slice(0, 6).map((product) => (
        <div
          key={product.id}
          className="flex flex-col justify-between gap-4 p-4 sm:flex-row sm:items-center"
        >
          <div className="flex items-center gap-4">
            <img
              src={product.images[0] || "/images/iphone-15-pro.jpg"}
              alt={product.modelName}
              className="h-12 w-12 rounded-xl border border-[#e8e4dc] object-cover"
            />
            <div>
              <p className="font-display text-sm font-semibold text-[#1a1a1a]">
                {product.modelName}
              </p>
              <p className="text-xs text-[#6b6866]">
                {product.condition === "used" ? "Pre-Owned" : "New"} ·{" "}
                {product.branch} · {formatINR(product.price)}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <span
              className={`rounded-full px-2.5 py-0.5 text-[11px] font-semibold ${
                product.active
                  ? "bg-emerald-100 text-emerald-800"
                  : "bg-stone-200 text-stone-700"
              }`}
            >
              {product.active ? "Active" : "Hidden"}
            </span>
            <Link
              href={`/admin/products/${product.id}`}
              className="text-xs font-semibold text-[#8b7355] hover:underline"
            >
              Edit
            </Link>
            <button
              type="button"
              onClick={() => handleDelete(product.id)}
              className="text-xs font-semibold text-red-600 hover:underline"
            >
              Delete
            </button>
          </div>
        </div>
      ))}
    </div>
  );
}
