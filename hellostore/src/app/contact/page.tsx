import React from "react";
import { Mail } from "lucide-react";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { FloatingWhatsApp } from "@/components/FloatingWhatsApp";
import { BranchList } from "@/components/BranchList";
import { getSiteSettings } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function ContactPage() {
  const settings = await getSiteSettings();

  return (
    <div className="flex min-h-screen flex-col bg-[#f7f5f1]">
      <Navbar />

      <main className="flex-1">
        <div className="mx-auto max-w-7xl px-4 py-14 sm:px-6 lg:px-8">
          <div className="max-w-2xl border-b border-[#e8e4dc] pb-10">
            <p className="text-[11px] font-semibold uppercase tracking-[0.22em] text-[#8b7355]">
              CONTACT US
            </p>
            <h1 className="mt-2 font-display text-4xl font-semibold tracking-tight text-[#1a1a1a] sm:text-5xl">
              Get in Touch.
            </h1>
            <p className="mt-4 text-base text-[#6b6866]">
              Reach any of our five Kerala branches directly on WhatsApp or by
              phone.
            </p>
          </div>

          <div className="mt-10">
            <BranchList />
          </div>

          <div className="mt-12 rounded-2xl border border-[#e8e4dc] bg-white p-8 sm:flex sm:items-center sm:justify-between">
            <div>
              <h2 className="font-display text-2xl font-semibold text-[#1a1a1a]">
                Prefer email?
              </h2>
              <p className="mt-1 text-sm text-[#6b6866]">
                Send us an email for bulk enquiries, corporate orders, or
                general support.
              </p>
            </div>
            <a
              href="mailto:info@hellostoreonline.com"
              className="mt-5 inline-flex items-center gap-2 rounded-full bg-[#141210] px-6 py-3 text-sm font-medium text-white transition-colors hover:bg-[#8b7355] sm:mt-0"
            >
              <Mail className="h-4 w-4" />
              info@hellostoreonline.com
            </a>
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
