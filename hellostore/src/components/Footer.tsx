import React from "react";
import Link from "next/link";
import { BRANCHES } from "@/lib/constants";
import { Logo } from "./Logo";

export function Footer() {
  return (
    <footer className="bg-[#141210] text-[#f7f5f1]">
      <div className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 gap-12 md:grid-cols-2 lg:grid-cols-4">
          {/* Brand */}
          <div className="space-y-4">
            <Logo variant="light" />
            <p className="text-sm leading-relaxed text-[#9a9896]">
              Apple reseller across five stores in Kerala. New and certified
              pre-owned iPhones, MacBooks, iPads, and accessories with warranty
              included.
            </p>
          </div>

          {/* Navigate */}
          <div>
            <p className="mb-4 text-[11px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
              NAVIGATE
            </p>
            <ul className="space-y-2.5 text-sm">
              <li>
                <Link
                  href="/"
                  className="text-[#c9b8a0] transition-colors hover:text-white"
                >
                  Home
                </Link>
              </li>
              <li>
                <Link
                  href="/products"
                  className="text-[#c9b8a0] transition-colors hover:text-white"
                >
                  Products
                </Link>
              </li>
              <li>
                <Link
                  href="/stores"
                  className="text-[#c9b8a0] transition-colors hover:text-white"
                >
                  Stores
                </Link>
              </li>
              <li>
                <Link
                  href="/contact"
                  className="text-[#c9b8a0] transition-colors hover:text-white"
                >
                  Contact
                </Link>
              </li>
            </ul>
          </div>

          {/* Our Stores */}
          <div>
            <p className="mb-4 text-[11px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
              OUR STORES
            </p>
            <ul className="space-y-2.5 text-sm">
              {BRANCHES.map((branch) => (
                <li key={branch.name}>
                  <a
                    href={branch.mapsUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="text-[#c9b8a0] transition-colors hover:text-white"
                  >
                    {branch.name}
                  </a>
                </li>
              ))}
            </ul>
          </div>

          {/* Get in Touch */}
          <div>
            <p className="mb-4 text-[11px] font-semibold uppercase tracking-[0.18em] text-[#9a9896]">
              GET IN TOUCH
            </p>
            <ul className="space-y-2.5 text-sm text-[#c9b8a0]">
              <li>
                <a
                  href="mailto:info@hellostoreonline.com"
                  className="transition-colors hover:text-white"
                >
                  info@hellostoreonline.com
                </a>
              </li>
              <li>
                <a
                  href="https://instagram.com"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="transition-colors hover:text-white"
                >
                  Instagram
                </a>
              </li>
              <li>
                <a
                  href="https://facebook.com"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="transition-colors hover:text-white"
                >
                  Facebook
                </a>
              </li>
            </ul>
          </div>
        </div>

        <div className="mt-14 flex flex-col items-start justify-between gap-4 border-t border-white/10 pt-8 text-xs text-[#9a9896] sm:flex-row sm:items-center">
          <p>© 2026 Hello Store · Kerala, India</p>
          <p>Genuine Apple products · Warranty included</p>
        </div>
      </div>
    </footer>
  );
}
