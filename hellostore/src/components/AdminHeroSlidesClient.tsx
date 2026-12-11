"use client";

import React, { useState } from "react";
import { Plus, Trash2, Upload } from "lucide-react";
import { HeroSlide } from "@/lib/types";

export function AdminHeroSlidesClient({
  initialSlides,
}: {
  initialSlides: HeroSlide[];
}) {
  const [slides, setSlides] = useState(initialSlides);
  const [showAdd, setShowAdd] = useState(false);
  const [title, setTitle] = useState("");
  const [subtitle, setSubtitle] = useState("");
  const [imageUrl, setImageUrl] = useState("/images/hero-1.jpg");
  const [order, setOrder] = useState("0");
  const [active, setActive] = useState(true);
  const [saving, setSaving] = useState(false);

  async function handleUpload(e: React.ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    if (!file) return;
    const fd = new FormData();
    fd.append("file", file);
    const res = await fetch("/api/upload", { method: "POST", body: fd });
    if (res.ok) {
      const data = await res.json();
      if (data.url) setImageUrl(data.url);
    }
  }

  async function handleCreate(e: React.FormEvent) {
    e.preventDefault();
    setSaving(true);
    try {
      const res = await fetch("/api/hero-slides", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          title,
          subtitle,
          imageUrl,
          order: Number(order || 0),
          active,
        }),
      });
      if (res.ok) {
        const created = await res.json();
        setSlides((prev) =>
          [...prev, created].sort((a, b) => a.order - b.order)
        );
        setShowAdd(false);
        setTitle("");
        setSubtitle("");
      }
    } finally {
      setSaving(false);
    }
  }

  async function toggleActive(slide: HeroSlide) {
    const res = await fetch(`/api/hero-slides/${slide.id}`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ active: !slide.active }),
    });
    if (res.ok) {
      const updated = await res.json();
      setSlides((prev) => prev.map((s) => (s.id === slide.id ? updated : s)));
    }
  }

  async function handleDelete(id: string) {
    if (!confirm("Delete this hero slide?")) return;
    const res = await fetch(`/api/hero-slides/${id}`, { method: "DELETE" });
    if (res.ok) {
      setSlides((prev) => prev.filter((s) => s.id !== id));
    }
  }

  return (
    <div className="mx-auto max-w-5xl space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
            HOMEPAGE
          </p>
          <h1 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a]">
            Hero Slides
          </h1>
        </div>
        <button
          type="button"
          onClick={() => setShowAdd((v) => !v)}
          className="inline-flex items-center gap-2 rounded-full bg-[#8b7355] px-5 py-2.5 text-xs font-semibold text-white transition-colors hover:bg-[#6d5942]"
        >
          <Plus className="h-4 w-4" />
          Add Slide
        </button>
      </div>

      {showAdd && (
        <form
          onSubmit={handleCreate}
          className="space-y-4 rounded-2xl border border-[#e8e4dc] bg-white p-6"
        >
          <h2 className="font-display text-lg font-semibold text-[#1a1a1a]">
            New Hero Slide
          </h2>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                Title
              </label>
              <input
                type="text"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="Showroom Kochi"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                Subtitle
              </label>
              <input
                type="text"
                value={subtitle}
                onChange={(e) => setSubtitle(e.target.value)}
                placeholder="Apple Devices"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                Order
              </label>
              <input
                type="number"
                value={order}
                onChange={(e) => setOrder(e.target.value)}
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <label className="inline-flex cursor-pointer items-center gap-2 rounded-full bg-[#141210] px-4 py-2 text-xs font-semibold text-white">
              <Upload className="h-3.5 w-3.5" />
              Upload Image
              <input
                type="file"
                accept="image/*"
                onChange={handleUpload}
                className="hidden"
              />
            </label>
            <input
              type="text"
              value={imageUrl}
              onChange={(e) => setImageUrl(e.target.value)}
              placeholder="Image URL"
              className="flex-1 rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2 text-sm outline-none focus:border-[#8b7355]"
            />
          </div>

          <label className="flex items-center gap-2 text-sm">
            <input
              type="checkbox"
              checked={active}
              onChange={(e) => setActive(e.target.checked)}
              className="accent-[#8b7355]"
            />
            <span>Active</span>
          </label>

          <div className="flex justify-end gap-3">
            <button
              type="button"
              onClick={() => setShowAdd(false)}
              className="rounded-full border border-[#e8e4dc] px-5 py-2 text-xs font-semibold text-[#6b6866]"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={saving}
              className="rounded-full bg-[#8b7355] px-6 py-2 text-xs font-semibold text-white"
            >
              {saving ? "Saving..." : "Save Slide"}
            </button>
          </div>
        </form>
      )}

      <div className="grid grid-cols-1 gap-5 md:grid-cols-2">
        {slides.map((slide, idx) => (
          <div
            key={slide.id}
            className="overflow-hidden rounded-2xl border border-[#e8e4dc] bg-white"
          >
            <div className="relative aspect-[16/9] bg-[#141210]">
              <img
                src={slide.imageUrl}
                alt={slide.title}
                className="h-full w-full object-cover"
              />
              <span className="absolute left-3 top-3 rounded-full bg-[#141210]/80 px-2.5 py-1 text-xs font-semibold text-white">
                #{slide.order ?? idx}
              </span>
            </div>
            <div className="flex items-center justify-between p-5">
              <div>
                <p className="font-display text-base font-semibold text-[#1a1a1a]">
                  {slide.title || `Slide ${idx + 1}`}
                </p>
                <p className="text-xs text-[#6b6866]">{slide.subtitle}</p>
              </div>
              <div className="flex items-center gap-3">
                <button
                  type="button"
                  onClick={() => toggleActive(slide)}
                  className={`rounded-full px-2.5 py-0.5 text-xs font-semibold ${
                    slide.active
                      ? "bg-emerald-100 text-emerald-800"
                      : "bg-stone-200 text-stone-700"
                  }`}
                >
                  {slide.active ? "Active" : "Hidden"}
                </button>
                <button
                  type="button"
                  onClick={() => handleDelete(slide.id)}
                  className="rounded-lg p-1.5 text-red-600 hover:bg-red-50"
                  aria-label="Delete slide"
                >
                  <Trash2 className="h-4 w-4" />
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
