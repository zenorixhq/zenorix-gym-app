import React from "react";
import Link from "next/link";
import { redirect } from "next/navigation";
import { Plus } from "lucide-react";
import { AdminShell } from "@/components/AdminShell";
import { AdminRecentProducts } from "@/components/AdminRecentProducts";
import { isAdminAuthenticated } from "@/lib/auth";
import {
  getHeroSlides,
  getProducts,
  getReviews,
  getStatistics,
} from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function AdminDashboardPage() {
  if (!(await isAdminAuthenticated())) {
    redirect("/admin/login");
  }

  const [products, reviews, activeSlides, statistics] = await Promise.all([
    getProducts(false),
    getReviews(false),
    getHeroSlides(true),
    getStatistics(),
  ]);
  const activeProducts = products.filter((p) => p.active);
  const pendingReviews = reviews.filter((r) => !r.approved);

  return (
    <AdminShell>
      <div className="mx-auto max-w-6xl space-y-8">
        {/* Top Bar */}
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
              OVERVIEW
            </p>
            <h1 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a]">
              Dashboard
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

        {/* 4 KPI Cards */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <div className="rounded-2xl border border-[#e8e4dc] bg-white p-5">
            <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-[#9a9896]">
              TOTAL PRODUCTS
            </p>
            <p className="mt-2 font-display text-3xl font-semibold text-[#1a1a1a]">
              {products.length}
            </p>
            <p className="mt-1 text-xs text-[#6b6866]">
              {activeProducts.length} active
            </p>
          </div>

          <div className="rounded-2xl border border-[#e8e4dc] bg-white p-5">
            <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-[#9a9896]">
              PENDING REVIEWS
            </p>
            <p className="mt-2 font-display text-3xl font-semibold text-[#1a1a1a]">
              {pendingReviews.length}
            </p>
            <p className="mt-1 text-xs text-[#6b6866]">awaiting approval</p>
          </div>

          <div className="rounded-2xl border border-[#e8e4dc] bg-white p-5">
            <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-[#9a9896]">
              ACTIVE SLIDES
            </p>
            <p className="mt-2 font-display text-3xl font-semibold text-[#1a1a1a]">
              {activeSlides.length}
            </p>
            <p className="mt-1 text-xs text-[#6b6866]">hero banners</p>
          </div>

          <div className="rounded-2xl border border-[#e8e4dc] bg-white p-5">
            <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-[#9a9896]">
              STATISTICS
            </p>
            <p className="mt-2 font-display text-3xl font-semibold text-[#1a1a1a]">
              {statistics.length}
            </p>
            <p className="mt-1 text-xs text-[#6b6866]">homepage counters</p>
          </div>
        </div>

        {/* 3 Quick Action Cards */}
        <div>
          <h2 className="mb-3 text-xs font-semibold uppercase tracking-[0.18em] text-[#6b6866]">
            Quick Actions
          </h2>
          <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
            <Link
              href="/admin/products/new"
              className="rounded-2xl border border-[#e8e4dc] bg-white p-5 transition-colors hover:border-[#8b7355]"
            >
              <p className="font-display text-base font-semibold text-[#1a1a1a]">
                Add New Product
              </p>
              <p className="mt-1 text-xs text-[#6b6866]">
                List a new or pre-owned Apple device
              </p>
            </Link>

            <Link
              href="/admin/reviews"
              className="rounded-2xl border border-[#e8e4dc] bg-white p-5 transition-colors hover:border-[#8b7355]"
            >
              <p className="font-display text-base font-semibold text-[#1a1a1a]">
                Moderate Reviews
              </p>
              <p className="mt-1 text-xs text-[#6b6866]">
                Approve or remove customer feedback
              </p>
            </Link>

            <Link
              href="/admin/settings"
              className="rounded-2xl border border-[#e8e4dc] bg-white p-5 transition-colors hover:border-[#8b7355]"
            >
              <p className="font-display text-base font-semibold text-[#1a1a1a]">
                Site Settings
              </p>
              <p className="mt-1 text-xs text-[#6b6866]">
                Update WhatsApp number & copy
              </p>
            </Link>
          </div>
        </div>

        {/* Recent Products */}
        <div>
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-xs font-semibold uppercase tracking-[0.18em] text-[#6b6866]">
              Recent Products
            </h2>
            <Link
              href="/admin/products"
              className="text-xs font-semibold text-[#8b7355] hover:underline"
            >
              View all →
            </Link>
          </div>
          <AdminRecentProducts initialProducts={products} />
        </div>
      </div>
    </AdminShell>
  );
}
