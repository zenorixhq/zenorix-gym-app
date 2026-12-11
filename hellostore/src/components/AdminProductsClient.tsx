"use client";

import React, { useMemo, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { Plus, Search } from "lucide-react";
import { Product } from "@/lib/types";
import { formatINR } from "@/lib/constants";

export function AdminProductsClient({
  initialProducts,
}: {
  initialProducts: Product[];
}) {
  const router = useRouter();
  const [products, setProducts] = useState(initialProducts);
  const [query, setQuery] = useState("");

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return products;
    return products.filter(
      (p) =>
        p.modelName.toLowerCase().includes(q) ||
        p.branch.toLowerCase().includes(q) ||
        p.color.toLowerCase().includes(q) ||
        p.category.toLowerCase().includes(q)
    );
  }, [products, query]);

  async function handleToggleActive(product: Product) {
    const res = await fetch(`/api/products/${product.id}`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ active: !product.active }),
    });
    if (res.ok) {
      const updated = await res.json();
      setProducts((prev) =>
        prev.map((p) => (p.id === product.id ? updated : p))
      );
      router.refresh();
    }
  }

  async function handleDelete(id: string) {
    if (!confirm("Are you sure you want to delete this product?")) return;
    const res = await fetch(`/api/products/${id}`, { method: "DELETE" });
    if (res.ok) {
      setProducts((prev) => prev.filter((p) => p.id !== id));
      router.refresh();
    }
  }

  return (
    <div className="mx-auto max-w-6xl space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
            CATALOG
          </p>
          <h1 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a]">
            Products
          </h1>
        </div>
        <Link
          href="/admin/products/new"
          className="inline-flex items-center gap-2 rounded-full bg-[#8b7355] px-5 py-2.5 text-xs font-semibold text-white transition-colors hover:bg-[#6d5942]"
        >
          <Plus className="h-4 w-4" />
          Add Product
        </Link>
      </div>

      {/* Search */}
      <div className="relative max-w-md">
        <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9a9896]" />
        <input
          type="text"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search by model, branch, color…"
          className="w-full rounded-xl border border-[#e8e4dc] bg-white py-2.5 pl-10 pr-4 text-sm outline-none focus:border-[#8b7355]"
        />
      </div>

      {/* Table */}
      <div className="overflow-x-auto rounded-2xl border border-[#e8e4dc] bg-white">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-[#e8e4dc] bg-[#f7f5f1]/60 text-[11px] font-semibold uppercase tracking-[0.14em] text-[#6b6866]">
            <tr>
              <th className="px-5 py-3.5">PRODUCT</th>
              <th className="px-5 py-3.5">CATEGORY</th>
              <th className="px-5 py-3.5">CONDITION</th>
              <th className="px-5 py-3.5">PRICE</th>
              <th className="px-5 py-3.5">BRANCH</th>
              <th className="px-5 py-3.5">STATUS</th>
              <th className="px-5 py-3.5 text-right">ACTIONS</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[#e8e4dc]">
            {filtered.length === 0 ? (
              <tr>
                <td
                  colSpan={7}
                  className="px-5 py-10 text-center text-sm text-[#6b6866]"
                >
                  No products found.
                </td>
              </tr>
            ) : (
              filtered.map((product) => (
                <tr key={product.id} className="hover:bg-[#f7f5f1]/40">
                  <td className="px-5 py-4">
                    <div className="flex items-center gap-3">
                      <img
                        src={product.images[0] || "/images/iphone-15-pro.jpg"}
                        alt={product.modelName}
                        className="h-10 w-10 rounded-lg border border-[#e8e4dc] object-cover"
                      />
                      <div>
                        <p className="font-semibold text-[#1a1a1a]">
                          {product.modelName}
                        </p>
                        <p className="text-xs text-[#9a9896]">
                          {[product.storage, product.color]
                            .filter(Boolean)
                            .join(" · ")}
                        </p>
                      </div>
                    </div>
                  </td>
                  <td className="px-5 py-4 capitalize text-[#6b6866]">
                    {product.category.replace("-", " ")}
                  </td>
                  <td className="px-5 py-4">
                    <span className="rounded-full bg-[#f7f5f1] px-2.5 py-1 text-xs font-medium text-[#1a1a1a]">
                      {product.condition === "used" ? "Used" : "New"}
                    </span>
                  </td>
                  <td className="px-5 py-4 font-semibold text-[#1a1a1a]">
                    {formatINR(product.price)}
                  </td>
                  <td className="px-5 py-4 text-[#6b6866]">{product.branch}</td>
                  <td className="px-5 py-4">
                    <button
                      type="button"
                      onClick={() => handleToggleActive(product)}
                      className={`rounded-full px-2.5 py-0.5 text-xs font-semibold ${
                        product.active
                          ? "bg-emerald-100 text-emerald-800"
                          : "bg-stone-200 text-stone-700"
                      }`}
                    >
                      {product.active ? "Active" : "Hidden"}
                    </button>
                  </td>
                  <td className="px-5 py-4 text-right">
                    <div className="inline-flex items-center gap-3">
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
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
