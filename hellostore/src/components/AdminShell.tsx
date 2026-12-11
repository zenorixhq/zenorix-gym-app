"use client";

import React, { useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  BarChart3,
  Image as ImageIcon,
  LayoutDashboard,
  LogOut,
  Menu,
  MessageSquare,
  Package,
  Settings,
  X,
} from "lucide-react";
import { Logo } from "./Logo";

const ADMIN_NAV = [
  { href: "/admin", label: "Dashboard", icon: LayoutDashboard },
  { href: "/admin/products", label: "Products", icon: Package },
  { href: "/admin/hero-slides", label: "Hero Slides", icon: ImageIcon },
  { href: "/admin/reviews", label: "Reviews", icon: MessageSquare },
  { href: "/admin/statistics", label: "Statistics", icon: BarChart3 },
  { href: "/admin/settings", label: "Settings", icon: Settings },
];

export function AdminShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const [mobileOpen, setMobileOpen] = useState(false);

  async function handleSignOut() {
    await fetch("/api/auth/logout", { method: "POST" });
    router.push("/admin/login");
    router.refresh();
  }

  const sidebarContent = (
    <div className="flex h-full flex-col justify-between p-5">
      <div>
        <div className="px-2 pb-6 pt-1">
          <Link href="/" className="block">
            <Logo variant="light" />
          </Link>
          <p className="mt-3 text-[10px] font-semibold uppercase tracking-[0.22em] text-[#9a9896]">
            ADMIN PANEL
          </p>
        </div>

        <nav className="mt-2 space-y-1">
          {ADMIN_NAV.map((item) => {
            const Icon = item.icon;
            const active =
              item.href === "/admin"
                ? pathname === "/admin"
                : pathname.startsWith(item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                onClick={() => setMobileOpen(false)}
                className={`flex items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-medium transition-colors ${
                  active
                    ? "bg-[#8b7355] text-white"
                    : "text-[#c9b8a0] hover:bg-white/5 hover:text-white"
                }`}
              >
                <Icon className="h-4 w-4 shrink-0" />
                <span>{item.label}</span>
              </Link>
            );
          })}
        </nav>
      </div>

      <div className="border-t border-white/10 pt-4">
        <button
          type="button"
          onClick={handleSignOut}
          className="flex w-full items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-medium text-[#9a9896] transition-colors hover:bg-white/5 hover:text-white"
        >
          <LogOut className="h-4 w-4 shrink-0" />
          <span>Sign Out</span>
        </button>
      </div>
    </div>
  );

  return (
    <div className="flex min-h-screen bg-[#f7f5f1]">
      {/* Desktop Fixed Sidebar */}
      <aside
        style={{ background: "#111110" }}
        className="hidden w-64 shrink-0 lg:block"
      >
        <div className="sticky top-0 h-screen">{sidebarContent}</div>
      </aside>

      {/* Mobile Header + Drawer */}
      <div className="flex flex-1 flex-col">
        <header
          style={{ background: "#111110" }}
          className="flex h-14 items-center justify-between px-4 text-white lg:hidden"
        >
          <Logo variant="light" />
          <button
            type="button"
            onClick={() => setMobileOpen((v) => !v)}
            className="rounded-lg p-1.5 text-white"
            aria-label="Toggle admin menu"
          >
            {mobileOpen ? (
              <X className="h-5 w-5" />
            ) : (
              <Menu className="h-5 w-5" />
            )}
          </button>
        </header>

        {mobileOpen && (
          <div
            style={{ background: "#111110" }}
            className="border-b border-white/10 lg:hidden"
          >
            {sidebarContent}
          </div>
        )}

        <main className="flex-1 p-5 sm:p-8 lg:p-10">{children}</main>
      </div>
    </div>
  );
}
