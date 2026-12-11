"use client";

import React, { useState } from "react";
import { Plus, Trash2 } from "lucide-react";
import { Statistic } from "@/lib/types";

export function AdminStatsClient({
  initialStats,
}: {
  initialStats: Statistic[];
}) {
  const [stats, setStats] = useState(initialStats);
  const [showAdd, setShowAdd] = useState(false);
  const [label, setLabel] = useState("");
  const [value, setValue] = useState("");
  const [order, setOrder] = useState("0");
  const [saving, setSaving] = useState(false);

  async function handleCreate(e: React.FormEvent) {
    e.preventDefault();
    setSaving(true);
    try {
      const res = await fetch("/api/statistics", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ label, value, order: Number(order || 0) }),
      });
      if (res.ok) {
        const created = await res.json();
        setStats((prev) =>
          [...prev, created].sort((a, b) => a.order - b.order)
        );
        setShowAdd(false);
        setLabel("");
        setValue("");
      }
    } finally {
      setSaving(false);
    }
  }

  async function handleDelete(id: string) {
    if (!confirm("Delete this statistic?")) return;
    const res = await fetch(`/api/statistics/${id}`, { method: "DELETE" });
    if (res.ok) {
      setStats((prev) => prev.filter((s) => s.id !== id));
    }
  }

  return (
    <div className="mx-auto max-w-4xl space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
            HOMEPAGE COUNTERS
          </p>
          <h1 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a]">
            Statistics
          </h1>
        </div>
        <button
          type="button"
          onClick={() => setShowAdd((v) => !v)}
          className="inline-flex items-center gap-2 rounded-full bg-[#8b7355] px-5 py-2.5 text-xs font-semibold text-white transition-colors hover:bg-[#6d5942]"
        >
          <Plus className="h-4 w-4" />
          Add Stat
        </button>
      </div>

      {showAdd && (
        <form
          onSubmit={handleCreate}
          className="space-y-4 rounded-2xl border border-[#e8e4dc] bg-white p-6"
        >
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                Value *
              </label>
              <input
                type="text"
                required
                value={value}
                onChange={(e) => setValue(e.target.value)}
                placeholder="e.g. 10,000+"
                className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
              />
            </div>
            <div>
              <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                Label *
              </label>
              <input
                type="text"
                required
                value={label}
                onChange={(e) => setLabel(e.target.value)}
                placeholder="e.g. Happy Customers"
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
              {saving ? "Saving..." : "Save Stat"}
            </button>
          </div>
        </form>
      )}

      {stats.length === 0 ? (
        <div className="rounded-2xl border border-[#e8e4dc] bg-white p-12 text-center text-sm text-[#6b6866]">
          No statistics configured yet.
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          {stats.map((stat) => (
            <div
              key={stat.id}
              className="flex items-center justify-between rounded-2xl border border-[#e8e4dc] bg-white p-5"
            >
              <div>
                <p className="font-display text-2xl font-semibold text-[#1a1a1a]">
                  {stat.value}
                </p>
                <p className="text-xs font-medium uppercase tracking-wider text-[#6b6866]">
                  {stat.label}
                </p>
              </div>
              <button
                type="button"
                onClick={() => handleDelete(stat.id)}
                className="rounded-lg p-2 text-red-600 hover:bg-red-50"
                aria-label="Delete statistic"
              >
                <Trash2 className="h-4 w-4" />
              </button>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
