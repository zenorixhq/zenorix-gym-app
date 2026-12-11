"use client";

import React, { useMemo, useState } from "react";
import { Check, Star, Trash2, X } from "lucide-react";
import { Review } from "@/lib/types";

type Tab = "pending" | "approved" | "all";

export function AdminReviewsClient({
  initialReviews,
}: {
  initialReviews: Review[];
}) {
  const [reviews, setReviews] = useState(initialReviews);
  const [tab, setTab] = useState<Tab>("pending");

  const filtered = useMemo(() => {
    if (tab === "pending") return reviews.filter((r) => !r.approved);
    if (tab === "approved") return reviews.filter((r) => r.approved);
    return reviews;
  }, [reviews, tab]);

  async function setApproved(id: string, approved: boolean) {
    const res = await fetch(`/api/reviews/${id}`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ approved }),
    });
    if (res.ok) {
      const updated = await res.json();
      setReviews((prev) => prev.map((r) => (r.id === id ? updated : r)));
    }
  }

  async function handleDelete(id: string) {
    if (!confirm("Delete this review?")) return;
    const res = await fetch(`/api/reviews/${id}`, { method: "DELETE" });
    if (res.ok) {
      setReviews((prev) => prev.filter((r) => r.id !== id));
    }
  }

  return (
    <div className="mx-auto max-w-5xl space-y-6">
      <div>
        <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
          MODERATION
        </p>
        <h1 className="mt-1 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a]">
          Reviews
        </h1>
      </div>

      {/* Tabs */}
      <div className="flex gap-2 border-b border-[#e8e4dc] pb-4">
        {(["pending", "approved", "all"] as Tab[]).map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => setTab(t)}
            className={`rounded-full px-4 py-1.5 text-xs font-semibold capitalize transition-colors ${
              tab === t
                ? "bg-[#141210] text-white"
                : "border border-[#e8e4dc] bg-white text-[#6b6866] hover:text-[#1a1a1a]"
            }`}
          >
            {t}
          </button>
        ))}
      </div>

      {filtered.length === 0 ? (
        <div className="rounded-2xl border border-[#e8e4dc] bg-white p-12 text-center text-sm text-[#6b6866]">
          No {tab === "all" ? "" : tab} reviews found.
        </div>
      ) : (
        <div className="space-y-4">
          {filtered.map((review) => (
            <div
              key={review.id}
              className="flex flex-col justify-between gap-4 rounded-2xl border border-[#e8e4dc] bg-white p-5 sm:flex-row sm:items-center"
            >
              <div className="space-y-1.5">
                <div className="flex items-center gap-3">
                  <span className="font-semibold text-[#1a1a1a]">
                    {review.customerName}
                  </span>
                  <span className="text-xs text-[#9a9896]">
                    {review.branch}
                  </span>
                  <span
                    className={`rounded-full px-2 py-0.5 text-[10px] font-semibold ${
                      review.approved
                        ? "bg-emerald-100 text-emerald-800"
                        : "bg-amber-100 text-amber-800"
                    }`}
                  >
                    {review.approved ? "Approved" : "Pending"}
                  </span>
                </div>
                <div className="flex items-center gap-0.5 text-[#8b7355]">
                  {Array.from({ length: 5 }).map((_, i) => (
                    <Star
                      key={i}
                      className={`h-3.5 w-3.5 ${
                        i < review.rating
                          ? "fill-[#8b7355] text-[#8b7355]"
                          : "text-[#e8e4dc]"
                      }`}
                    />
                  ))}
                </div>
                <p className="text-sm text-[#6b6866]">{review.comment}</p>
              </div>

              <div className="flex items-center gap-2">
                {!review.approved ? (
                  <button
                    type="button"
                    onClick={() => setApproved(review.id, true)}
                    className="inline-flex items-center gap-1 rounded-full bg-emerald-600 px-3.5 py-1.5 text-xs font-semibold text-white hover:bg-emerald-700"
                  >
                    <Check className="h-3.5 w-3.5" />
                    Approve
                  </button>
                ) : (
                  <button
                    type="button"
                    onClick={() => setApproved(review.id, false)}
                    className="inline-flex items-center gap-1 rounded-full border border-[#e8e4dc] px-3.5 py-1.5 text-xs font-semibold text-[#6b6866] hover:text-[#1a1a1a]"
                  >
                    <X className="h-3.5 w-3.5" />
                    Hide
                  </button>
                )}
                <button
                  type="button"
                  onClick={() => handleDelete(review.id)}
                  className="rounded-lg p-2 text-red-600 hover:bg-red-50"
                  aria-label="Delete review"
                >
                  <Trash2 className="h-4 w-4" />
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
