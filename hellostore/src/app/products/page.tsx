import React, { Suspense } from "react";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { FloatingWhatsApp } from "@/components/FloatingWhatsApp";
import { ProductsClient } from "@/components/ProductsClient";
import { getProducts, getSiteSettings } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function ProductsPage() {
  const [products, settings] = await Promise.all([
    getProducts(true),
    getSiteSettings(),
  ]);

  return (
    <div className="flex min-h-screen flex-col bg-[#f7f5f1]">
      <Navbar />
      <main className="flex-1">
        <Suspense
          fallback={
            <div className="mx-auto max-w-7xl px-4 py-16 text-sm text-[#6b6866]">
              Loading collection...
            </div>
          }
        >
          <ProductsClient
            products={products}
            whatsappNumber={settings.whatsappNumber}
          />
        </Suspense>
      </main>
      <Footer />
      <FloatingWhatsApp
        whatsappNumber={settings.whatsappNumber}
        defaultMessage={settings.defaultWhatsappMessage}
      />
    </div>
  );
}
