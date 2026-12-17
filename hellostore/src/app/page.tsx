import React from "react";
import Link from "next/link";
import { ArrowRight, Check } from "lucide-react";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { FloatingWhatsApp } from "@/components/FloatingWhatsApp";
import { HeroCarousel } from "@/components/HeroCarousel";
import { ProductCard } from "@/components/ProductCard";
import { ReviewSection } from "@/components/ReviewSection";
import { CATEGORIES } from "@/lib/constants";
import {
  getHeroSlides,
  getProducts,
  getReviews,
  getSiteSettings,
  getStatistics,
} from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function HomePage() {
  const [settings, slides, products, reviews, statistics] = await Promise.all([
    getSiteSettings(),
    getHeroSlides(true),
    getProducts(true),
    getReviews(true),
    getStatistics(),
  ]);

  return (
    <div className="flex min-h-screen flex-col bg-[#f7f5f1]">
      <Navbar />

      <main className="flex-1">
        {/* Split Hero */}
        <HeroCarousel slides={slides} settings={settings} />

        {/* Category Strip */}
        <section className="border-b border-[#e8e4dc] bg-white">
          <div className="mx-auto flex max-w-7xl flex-wrap items-center gap-x-8 gap-y-3 px-4 py-5 sm:px-6 lg:px-8">
            <span className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#9a9896]">
              BROWSE
            </span>
            <div className="flex flex-wrap items-center gap-x-7 gap-y-2">
              {CATEGORIES.map((cat) => (
                <Link
                  key={cat.value}
                  href={`/products?category=${cat.value}`}
                  className="text-sm font-medium text-[#1a1a1a] transition-colors hover:text-[#8b7355]"
                >
                  {cat.label}
                </Link>
              ))}
            </div>
          </div>
        </section>

        {/* Optional Statistics Section */}
        {statistics.length > 0 && (
          <section className="border-b border-[#e8e4dc] bg-[#f7f5f1] py-14">
            <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
              <div className="mb-8">
                <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
                  {settings.statsOverline}
                </p>
                <h2 className="mt-2 font-display text-2xl font-semibold tracking-tight text-[#1a1a1a]">
                  {settings.statsTitle}
                </h2>
              </div>
              <div className="grid grid-cols-2 gap-6 md:grid-cols-4">
                {statistics.map((stat) => (
                  <div
                    key={stat.id}
                    className="rounded-2xl border border-[#e8e4dc] bg-white p-6"
                  >
                    <p className="font-display text-3xl font-semibold text-[#1a1a1a]">
                      {stat.value}
                    </p>
                    <p className="mt-1 text-xs font-medium uppercase tracking-wider text-[#6b6866]">
                      {stat.label}
                    </p>
                  </div>
                ))}
              </div>
            </div>
          </section>
        )}

        {/* Featured Collection */}
        <section className="py-20">
          <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col items-start justify-between gap-4 sm:flex-row sm:items-end">
              <div>
                <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
                  {settings.productsOverline}
                </p>
                <h2 className="mt-2 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a] sm:text-4xl">
                  {settings.productsTitle}
                </h2>
              </div>
              <Link
                href="/products"
                className="inline-flex items-center gap-1.5 text-sm font-medium text-[#8b7355] transition-colors hover:text-[#6d5942]"
              >
                View all products
                <ArrowRight className="h-4 w-4" />
              </Link>
            </div>

            {products.length === 0 ? (
              <div className="mt-10 rounded-2xl border border-[#e8e4dc] bg-white p-12 text-center">
                <p className="text-sm text-[#6b6866]">
                  No active products yet. Add products from the admin panel.
                </p>
              </div>
            ) : (
              <div className="mt-10 grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3">
                {products.slice(0, 6).map((product) => (
                  <ProductCard
                    key={product.id}
                    product={product}
                    whatsappNumber={settings.whatsappNumber}
                  />
                ))}
              </div>
            )}
          </div>
        </section>

        {/* Comparison Section: New or Pre-Owned */}
        <section className="border-t border-[#e8e4dc] bg-white py-20">
          <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
            <div className="max-w-xl">
              <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
                WHICH SUITS YOU?
              </p>
              <h2 className="mt-2 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a] sm:text-4xl">
                New or Pre-Owned?
              </h2>
            </div>

            <div className="mt-10 grid grid-cols-1 gap-6 lg:grid-cols-2">
              {/* Option 01: Brand New */}
              <div className="flex flex-col overflow-hidden rounded-2xl border border-[#e8e4dc] bg-[#f7f5f1]">
                <div className="bg-[#141210] p-7 text-white">
                  <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#c9b8a0]">
                    OPTION 01
                  </p>
                  <h3 className="mt-2 font-display text-2xl font-semibold">
                    Brand New
                  </h3>
                  <p className="mt-1 text-sm text-[#9a9896]">
                    Sealed straight from Apple.
                  </p>
                </div>
                <div className="flex flex-1 flex-col justify-between p-7">
                  <ul className="space-y-3.5 text-sm text-[#1a1a1a]">
                    {[
                      "Factory sealed box with original accessories",
                      "Latest iPhone, MacBook & iPad models",
                      "Full Apple manufacturer warranty",
                      "Eligible for AppleCare+ coverage",
                      "100% verified & genuine serial number",
                    ].map((item) => (
                      <li key={item} className="flex items-start gap-3">
                        <Check className="mt-0.5 h-4 w-4 shrink-0 text-[#8b7355]" />
                        <span>{item}</span>
                      </li>
                    ))}
                  </ul>
                  <div className="mt-8">
                    <Link
                      href="/products?condition=new"
                      className="inline-flex items-center gap-2 rounded-full bg-[#141210] px-6 py-3 text-xs font-semibold text-white transition-colors hover:bg-[#8b7355]"
                    >
                      Shop New iPhones
                      <ArrowRight className="h-3.5 w-3.5" />
                    </Link>
                  </div>
                </div>
              </div>

              {/* Option 02: Certified Pre-Owned */}
              <div className="flex flex-col overflow-hidden rounded-2xl border border-[#e8e4dc] bg-[#f7f5f1]">
                <div className="bg-[#8b7355] p-7 text-white">
                  <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-white/80">
                    OPTION 02
                  </p>
                  <h3 className="mt-2 font-display text-2xl font-semibold">
                    Certified Pre-Owned
                  </h3>
                  <p className="mt-1 text-sm text-white/80">
                    Inspected, graded & warranted.
                  </p>
                </div>
                <div className="flex flex-1 flex-col justify-between p-7">
                  <ul className="space-y-3.5 text-sm text-[#1a1a1a]">
                    {[
                      "Grade A cosmetic condition, multi-point tested",
                      "Up to 40% less than retail price",
                      "Hello Store warranty included on every device",
                      "Battery health tested & transparently disclosed",
                      "Popular models from iPhone 13 to 15 Pro",
                    ].map((item) => (
                      <li key={item} className="flex items-start gap-3">
                        <Check className="mt-0.5 h-4 w-4 shrink-0 text-[#8b7355]" />
                        <span>{item}</span>
                      </li>
                    ))}
                  </ul>
                  <div className="mt-8">
                    <Link
                      href="/products?condition=used"
                      className="inline-flex items-center gap-2 rounded-full bg-[#8b7355] px-6 py-3 text-xs font-semibold text-white transition-colors hover:bg-[#6d5942]"
                    >
                      Shop Pre-Owned
                      <ArrowRight className="h-3.5 w-3.5" />
                    </Link>
                  </div>
                </div>
              </div>
            </div>

            <p className="mt-8 text-center text-sm text-[#6b6866]">
              Still not sure? Walk into any of our stores and we&apos;ll show
              you both side by side.
            </p>
          </div>
        </section>

        {/* Customer Reviews */}
        <ReviewSection
          initialReviews={reviews}
          overline={settings.reviewsOverline}
          title={settings.reviewsTitle}
        />

        {/* Bottom Bronze CTA Banner */}
        <section className="bg-[#8b7355] py-20 text-white">
          <div className="mx-auto flex max-w-7xl flex-col items-start justify-between gap-8 px-4 sm:px-6 lg:flex-row lg:items-center lg:px-8">
            <div>
              <h2 className="font-display text-3xl font-semibold tracking-tight sm:text-4xl">
                Come see us in Kerala.
              </h2>
              <p className="mt-3 max-w-xl text-base text-white/85">
                Five stores. Walk in, try the device, talk to the team.
              </p>
            </div>
            <div className="flex flex-wrap items-center gap-4">
              <Link
                href="/products"
                className="rounded-full bg-white px-6 py-3.5 text-sm font-semibold text-[#141210] transition-colors hover:bg-[#f7f5f1]"
              >
                Browse Collection
              </Link>
              <Link
                href="/stores"
                className="rounded-full border border-white/40 px-6 py-3.5 text-sm font-semibold text-white transition-colors hover:bg-white/10"
              >
                Find a Store
              </Link>
            </div>
          </div>
        </section>
      </main>

      <Footer />
      <FloatingWhatsApp
        whatsappNumber={settings.whatsappNumber}
        defaultMessage={settings.defaultWhatsappMessage}
      />
    </div>
  );
}
