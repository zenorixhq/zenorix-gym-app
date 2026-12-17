import React from "react";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { FloatingWhatsApp } from "@/components/FloatingWhatsApp";
import { BranchList } from "@/components/BranchList";
import { getSiteSettings } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function StoresPage() {
  const settings = await getSiteSettings();

  return (
    <div className="flex min-h-screen flex-col bg-[#f7f5f1]">
      <Navbar />

      <main className="flex-1">
        <div className="mx-auto max-w-7xl px-4 py-14 sm:px-6 lg:px-8">
          <div className="max-w-2xl border-b border-[#e8e4dc] pb-10">
            <p className="text-[11px] font-semibold uppercase tracking-[0.22em] text-[#8b7355]">
              OUR STORES
            </p>
            <h1 className="mt-2 font-display text-4xl font-semibold tracking-tight text-[#1a1a1a] sm:text-5xl">
              Five Stores Across Kerala.
            </h1>
            <p className="mt-4 text-base text-[#6b6866]">
              Walk in to inspect any device in person, check battery health, and
              get instant support from our team.
            </p>
          </div>

          <div className="mt-10">
            <BranchList />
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
