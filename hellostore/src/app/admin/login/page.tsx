"use client";

import React, { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft } from "lucide-react";
import { Logo } from "@/components/Logo";

export default function AdminLoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError("");
    setLoading(true);
    try {
      const res = await fetch("/api/auth/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email, password }),
      });
      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error || "Invalid credentials");
      }
      router.push("/admin");
      router.refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Sign in failed");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-[#f7f5f1] px-4 py-12">
      <div className="w-full max-w-md rounded-2xl border border-[#e8e4dc] bg-white p-8 shadow-xs">
        <Logo variant="dark" />

        <div className="mt-8">
          <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
            ADMIN PANEL
          </p>
          <h1 className="mt-1.5 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a]">
            Sign in
          </h1>
        </div>

        <form onSubmit={handleSubmit} className="mt-7 space-y-5">
          <div>
            <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-[0.16em] text-[#6b6866]">
              EMAIL
            </label>
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="admin@hellostore.in"
              className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-4 py-3 text-sm text-[#1a1a1a] outline-none transition-colors focus:border-[#8b7355]"
            />
          </div>

          <div>
            <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-[0.16em] text-[#6b6866]">
              PASSWORD
            </label>
            <input
              type="password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="••••••••"
              className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-4 py-3 text-sm text-[#1a1a1a] outline-none transition-colors focus:border-[#8b7355]"
            />
          </div>

          {error && (
            <p className="rounded-xl bg-red-50 px-3.5 py-2.5 text-xs font-medium text-red-700">
              {error}
            </p>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-full bg-[#141210] py-3.5 text-sm font-semibold text-white transition-colors hover:bg-[#8b7355] disabled:opacity-60"
          >
            {loading ? "Signing in..." : "Sign in"}
          </button>
        </form>

        <div className="mt-6 border-t border-[#e8e4dc] pt-5">
          <Link
            href="/"
            className="inline-flex items-center gap-1.5 text-xs font-medium text-[#6b6866] transition-colors hover:text-[#1a1a1a]"
          >
            <ArrowLeft className="h-3.5 w-3.5" />
            Back to store
          </Link>
        </div>
      </div>
    </div>
  );
}
