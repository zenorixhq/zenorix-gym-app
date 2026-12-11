"use client";

import React, { useEffect, useState } from "react";
import Link from "next/link";
import { ArrowRight } from "lucide-react";
import { HeroSlide, SiteSettings } from "@/lib/types";

interface HeroCarouselProps {
  slides: HeroSlide[];
  settings: SiteSettings;
}

export function HeroCarousel({ slides, settings }: HeroCarouselProps) {
  const activeSlides =
    slides.length > 0
      ? slides
      : [
          {
            id: "default-1",
            order: 0,
            title: "Hello Store Kochi",
            subtitle: "Apple Showroom",
            imageUrl: "/images/hero-1.jpg",
            active: true,
          },
        ];

  const [current, setCurrent] = useState(0);

  useEffect(() => {
    if (activeSlides.length <= 1) return;
    const timer = setInterval(() => {
      setCurrent((prev) => (prev + 1) % activeSlides.length);
    }, 5500);
    return () => clearInterval(timer);
  }, [activeSlides.length]);

  return (
    <section className="relative overflow-hidden bg-[#141210] text-white">
      <div className="mx-auto grid max-w-7xl grid-cols-1 lg:grid-cols-12">
        {/* Left column */}
        <div className="flex flex-col justify-center px-6 py-16 sm:px-10 lg:col-span-6 lg:py-28 lg:pl-8 lg:pr-12">
          <p className="mb-5 text-[11px] font-semibold uppercase tracking-[0.22em] text-[#8b7355]">
            {settings.heroOverline}
          </p>
          <h1 className="font-display text-5xl font-semibold leading-[0.92] tracking-[-0.04em] text-white sm:text-6xl lg:text-7xl">
            {settings.heroTitle}
            <br />
            <span className="text-[#9a9896]">{settings.heroTitleMuted}</span>
          </h1>
          <p className="mt-7 max-w-md text-base leading-relaxed text-[#c9b8a0]/90 sm:text-[17px]">
            {settings.heroSubtitle}
          </p>

          <div className="mt-10 flex flex-wrap items-center gap-4">
            <Link
              href="/products"
              className="inline-flex items-center gap-2 rounded-full bg-white px-6 py-3.5 text-sm font-medium text-[#141210] transition-colors hover:bg-[#f7f5f1]"
            >
              Browse Collection
              <ArrowRight className="h-4 w-4" />
            </Link>
            <Link
              href="/stores"
              className="inline-flex items-center rounded-full border border-white/20 bg-[#141210] px-6 py-3.5 text-sm font-medium text-white transition-colors hover:border-[#8b7355] hover:bg-white/5"
            >
              Find a Store
            </Link>
          </div>
        </div>

        {/* Right column carousel */}
        <div className="relative min-h-[360px] sm:min-h-[440px] lg:col-span-6 lg:min-h-[600px]">
          {activeSlides.map((slide, idx) => (
            <div
              key={slide.id}
              className={`absolute inset-0 transition-opacity duration-700 ${
                idx === current ? "opacity-100" : "pointer-events-none opacity-0"
              }`}
            >
              <img
                src={slide.imageUrl}
                alt={slide.title || "Hello Store Showroom"}
                className="h-full w-full object-cover"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-[#141210]/70 via-transparent to-[#141210]/20 lg:bg-gradient-to-r lg:from-[#141210] lg:via-transparent lg:to-transparent" />
            </div>
          ))}

          {/* Slide pills */}
          {activeSlides.length > 1 && (
            <div className="absolute bottom-6 left-6 z-10 flex items-center gap-2">
              {activeSlides.map((slide, idx) => (
                <button
                  key={slide.id}
                  type="button"
                  onClick={() => setCurrent(idx)}
                  className={`rounded-full px-3.5 py-1.5 text-xs font-medium transition-all ${
                    idx === current
                      ? "bg-white text-[#141210]"
                      : "bg-[#141210]/70 text-white/80 backdrop-blur-sm hover:bg-[#141210]"
                  }`}
                >
                  Slide {idx + 1}
                </button>
              ))}
            </div>
          )}

          {/* Vertical branch strip */}
          <div className="pointer-events-none absolute right-4 top-1/2 z-10 hidden -translate-y-1/2 [writing-mode:vertical-rl] sm:block">
            <span className="text-[10px] font-medium uppercase tracking-[0.28em] text-white/70">
              KOCHI · PALAKKAD · KONDOTTY · TIRUR · PERINTHALMANNA
            </span>
          </div>
        </div>
      </div>
    </section>
  );
}
