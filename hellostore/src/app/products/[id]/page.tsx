import React from "react";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft, MessageCircle } from "lucide-react";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { FloatingWhatsApp } from "@/components/FloatingWhatsApp";
import {
  buildWhatsappUrl,
  formatINR,
  getBranchWhatsapp,
} from "@/lib/constants";
import { getProductById, getSiteSettings } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function ProductDetailPage(props: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await props.params;
  const product = await getProductById(id);
  if (!product) {
    notFound();
  }

  const settings = await getSiteSettings();
  const mainImage = product.images[0] || "/images/iphone-15-pro.jpg";
  const isUsed = product.condition === "used";
  const specs = [product.storage, product.color, product.batteryHealth]
    .filter(Boolean)
    .join(" · ");
  const targetPhone = getBranchWhatsapp(
    product.branch,
    settings.whatsappNumber
  );
  const whatsappUrl = buildWhatsappUrl(
    targetPhone,
    `Hi Hello Store${product.branch !== "All Branches" ? ` (${product.branch})` : ""}, I'm interested in ${product.modelName} (${specs}) listed at ${formatINR(product.price)}.`
  );

  return (
    <div className="flex min-h-screen flex-col bg-[#f7f5f1]">
      <Navbar />

      <main className="flex-1">
        <div className="mx-auto max-w-7xl px-4 py-10 sm:px-6 lg:px-8">
          <Link
            href="/products"
            className="inline-flex items-center gap-2 text-sm font-medium text-[#6b6866] transition-colors hover:text-[#1a1a1a]"
          >
            <ArrowLeft className="h-4 w-4" />
            All products
          </Link>

          <div className="mt-8 grid grid-cols-1 gap-10 lg:grid-cols-12">
            {/* Left: Product Image */}
            <div className="lg:col-span-6">
              <div className="overflow-hidden rounded-2xl border border-[#e8e4dc] bg-white">
                <img
                  src={mainImage}
                  alt={product.modelName}
                  className="aspect-square w-full object-cover"
                />
              </div>
              {product.images.length > 1 && (
                <div className="mt-4 grid grid-cols-4 gap-3">
                  {product.images.map((img, idx) => (
                    <div
                      key={idx}
                      className="overflow-hidden rounded-xl border border-[#e8e4dc] bg-white"
                    >
                      <img
                        src={img}
                        alt={`${product.modelName} view ${idx + 1}`}
                        className="aspect-square w-full object-cover"
                      />
                    </div>
                  ))}
                </div>
              )}
            </div>

            {/* Right: Details */}
            <div className="flex flex-col justify-start lg:col-span-6">
              <div>
                <span
                  className={`inline-block rounded-full px-3 py-1 text-[11px] font-semibold uppercase tracking-wider ${
                    isUsed
                      ? "bg-[#141210] text-white"
                      : "bg-[#8b7355] text-white"
                  }`}
                >
                  {isUsed ? "PRE-OWNED" : "BRAND NEW"}
                </span>

                <h1 className="mt-4 font-display text-4xl font-semibold tracking-tight text-[#1a1a1a] sm:text-5xl">
                  {product.modelName}
                </h1>

                <p className="mt-4 font-display text-3xl font-semibold text-[#1a1a1a]">
                  {formatINR(product.price)}
                </p>
              </div>

              {/* 2x2 + Full-width Spec Cards */}
              <div className="mt-8 grid grid-cols-2 gap-3">
                <div className="rounded-xl border border-[#e8e4dc] bg-white p-4">
                  <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
                    STORAGE
                  </p>
                  <p className="mt-1 font-display text-base font-semibold text-[#1a1a1a]">
                    {product.storage || "—"}
                  </p>
                </div>

                <div className="rounded-xl border border-[#e8e4dc] bg-white p-4">
                  <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
                    COLOR
                  </p>
                  <p className="mt-1 font-display text-base font-semibold text-[#1a1a1a]">
                    {product.color || "—"}
                  </p>
                </div>

                <div className="rounded-xl border border-[#e8e4dc] bg-white p-4">
                  <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
                    BATTERY
                  </p>
                  <p className="mt-1 font-display text-base font-semibold text-[#1a1a1a]">
                    {product.batteryHealth || (isUsed ? "Tested" : "100%")}
                  </p>
                </div>

                <div className="rounded-xl border border-[#e8e4dc] bg-white p-4">
                  <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
                    WARRANTY
                  </p>
                  <p className="mt-1 font-display text-base font-semibold text-[#1a1a1a]">
                    {product.warrantyMonths > 0
                      ? `${product.warrantyMonths} months`
                      : "Included"}
                  </p>
                </div>

                <div className="col-span-2 rounded-xl border border-[#e8e4dc] bg-white p-4">
                  <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
                    AVAILABLE AT
                  </p>
                  <p className="mt-1 font-display text-base font-semibold text-[#1a1a1a]">
                    {product.branch === "All Branches"
                      ? "All Hello Store Branches"
                      : `Hello Store ${product.branch}`}
                  </p>
                </div>
              </div>

              {product.description && (
                <div className="mt-6 rounded-xl border border-[#e8e4dc] bg-white p-5">
                  <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
                    DEVICE NOTES
                  </p>
                  <p className="mt-2 text-sm leading-relaxed text-[#6b6866]">
                    {product.description}
                  </p>
                </div>
              )}

              <div className="mt-8">
                <a
                  href={whatsappUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="flex w-full items-center justify-center gap-2.5 rounded-full bg-[#25D366] px-6 py-4 text-sm font-semibold text-white shadow-sm transition-opacity hover:opacity-95"
                >
                  <MessageCircle className="h-5 w-5" />
                  Enquire on WhatsApp
                </a>
                <p className="mt-3 text-center text-xs text-[#9a9896]">
                  We usually reply within a few minutes.
                </p>
              </div>
            </div>
          </div>
        </div>
      </main>

      <Footer />
      <FloatingWhatsApp
        whatsappNumber={settings.whatsappNumber}
        defaultMessage={settings.defaultWhatsappMessage}
      />
    </div>
  );
}
