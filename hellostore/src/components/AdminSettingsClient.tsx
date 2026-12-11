"use client";

import React, { useState } from "react";
import { SiteSettings } from "@/lib/types";

export function AdminSettingsClient({
  initialSettings,
}: {
  initialSettings: SiteSettings;
}) {
  const [settings, setSettings] = useState<SiteSettings>(initialSettings);
  const [saving, setSaving] = useState(false);
  const [saved, setSaved] = useState(false);

  function updateField<K extends keyof SiteSettings>(
    key: K,
    value: SiteSettings[K]
  ) {
    setSettings((prev) => ({ ...prev, [key]: value }));
    setSaved(false);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setSaving(true);
    setSaved(false);
    try {
      const res = await fetch("/api/site-settings", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(settings),
      });
      if (res.ok) {
        const updated = await res.json();
        setSettings(updated);
        setSaved(true);
      }
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="mx-auto max-w-4xl space-y-6">
      <div>
        <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
          CONFIGURATION
        </p>
        <h1 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a]">
          Settings
        </h1>
      </div>

      <form onSubmit={handleSubmit} className="space-y-6">
        {/* General */}
        <section className="space-y-4 rounded-2xl border border-[#e8e4dc] bg-white p-6">
          <h2 className="text-xs font-semibold uppercase tracking-[0.18em] text-[#8b7355]">
            General
          </h2>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                SITE NAME
              </label>
              <input
                type="text"
                value={settings.siteName}
                onChange={(e) => updateField("siteName", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                SITE TAGLINE
              </label>
              <input
                type="text"
                value={settings.siteTagline}
                onChange={(e) => updateField("siteTagline", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
          </div>
        </section>

        {/* WhatsApp */}
        <section className="space-y-4 rounded-2xl border border-[#e8e4dc] bg-white p-6">
          <h2 className="text-xs font-semibold uppercase tracking-[0.18em] text-[#8b7355]">
            WhatsApp
          </h2>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                WHATSAPP NUMBER (with country code)
              </label>
              <input
                type="text"
                value={settings.whatsappNumber}
                onChange={(e) => updateField("whatsappNumber", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                DEFAULT MESSAGE
              </label>
              <input
                type="text"
                value={settings.defaultWhatsappMessage}
                onChange={(e) =>
                  updateField("defaultWhatsappMessage", e.target.value)
                }
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
          </div>
        </section>

        {/* Section Titles & Subtitles */}
        <section className="space-y-5 rounded-2xl border border-[#e8e4dc] bg-white p-6">
          <h2 className="text-xs font-semibold uppercase tracking-[0.18em] text-[#8b7355]">
            Section Titles & Subtitles
          </h2>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                HERO OVERLINE
              </label>
              <input
                type="text"
                value={settings.heroOverline}
                onChange={(e) => updateField("heroOverline", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                HERO TITLE
              </label>
              <input
                type="text"
                value={settings.heroTitle}
                onChange={(e) => updateField("heroTitle", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div className="sm:col-span-2">
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                HERO SUBTITLE
              </label>
              <textarea
                rows={2}
                value={settings.heroSubtitle}
                onChange={(e) => updateField("heroSubtitle", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                PRODUCTS OVERLINE
              </label>
              <input
                type="text"
                value={settings.productsOverline}
                onChange={(e) =>
                  updateField("productsOverline", e.target.value)
                }
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                PRODUCTS TITLE
              </label>
              <input
                type="text"
                value={settings.productsTitle}
                onChange={(e) => updateField("productsTitle", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                REVIEWS OVERLINE
              </label>
              <input
                type="text"
                value={settings.reviewsOverline}
                onChange={(e) => updateField("reviewsOverline", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                REVIEWS TITLE
              </label>
              <input
                type="text"
                value={settings.reviewsTitle}
                onChange={(e) => updateField("reviewsTitle", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                STATS OVERLINE
              </label>
              <input
                type="text"
                value={settings.statsOverline}
                onChange={(e) => updateField("statsOverline", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                STATS TITLE
              </label>
              <input
                type="text"
                value={settings.statsTitle}
                onChange={(e) => updateField("statsTitle", e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
          </div>
        </section>

        <div className="flex items-center justify-end gap-4">
          {saved && (
            <span className="text-xs font-semibold text-emerald-700">
              Settings saved!
            </span>
          )}
          <button
            type="submit"
            disabled={saving}
            className="rounded-full bg-[#8b7355] px-7 py-3 text-xs font-semibold text-white transition-colors hover:bg-[#6d5942] disabled:opacity-60"
          >
            {saving ? "Saving..." : "Save Settings"}
          </button>
        </div>
      </form>
    </div>
  );
}
