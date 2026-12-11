"use client";

import React, { useState } from "react";
import { Star, X } from "lucide-react";
import { Review } from "@/lib/types";
import { BRANCHES } from "@/lib/constants";

interface ReviewSectionProps {
  initialReviews: Review[];
  overline: string;
  title: string;
}

export function ReviewSection({
  initialReviews,
  overline,
  title,
}: ReviewSectionProps) {
  const [reviews] = useState<Review[]>(initialReviews);
  const [open, setOpen] = useState(false);
  const [customerName, setCustomerName] = useState("");
  const [branch, setBranch] = useState("Kochi");
  const [rating, setRating] = useState(5);
  const [comment, setComment] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [error, setError] = useState("");

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setError("");
    try {
      const res = await fetch("/api/reviews", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ customerName, branch, rating, comment }),
      });
      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error || "Could not submit review");
      }
      setSubmitted(true);
      setCustomerName("");
      setComment("");
      setRating(5);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Something went wrong");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <section className="border-t border-[#e8e4dc] bg-[#f7f5f1] py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col items-start justify-between gap-4 sm:flex-row sm:items-end">
          <div>
            <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
              {overline}
            </p>
            <h2 className="mt-2 font-display text-3xl font-semibold tracking-tight text-[#1a1a1a] sm:text-4xl">
              {title}
            </h2>
          </div>
          <button
            type="button"
            onClick={() => {
              setSubmitted(false);
              setError("");
              setOpen(true);
            }}
            className="rounded-full border border-[#e8e4dc] bg-white px-5 py-2.5 text-xs font-semibold text-[#1a1a1a] transition-colors hover:border-[#8b7355] hover:text-[#8b7355]"
          >
            Leave a Review
          </button>
        </div>

        {reviews.length === 0 ? (
          <div className="mt-10 rounded-2xl border border-[#e8e4dc] bg-white px-6 py-12 text-center">
            <p className="text-sm text-[#6b6866]">
              No reviews yet. Be the first to share your experience.
            </p>
          </div>
        ) : (
          <div className="mt-10 grid grid-cols-1 gap-6 md:grid-cols-3">
            {reviews.map((review) => (
              <div
                key={review.id}
                className="flex flex-col justify-between rounded-2xl border border-[#e8e4dc] bg-white p-6"
              >
                <div>
                  <div className="flex items-center gap-1 text-[#8b7355]">
                    {Array.from({ length: 5 }).map((_, i) => (
                      <Star
                        key={i}
                        className={`h-4 w-4 ${
                          i < review.rating
                            ? "fill-[#8b7355] text-[#8b7355]"
                            : "text-[#e8e4dc]"
                        }`}
                      />
                    ))}
                  </div>
                  <p className="mt-4 text-sm leading-relaxed text-[#1a1a1a]">
                    &ldquo;{review.comment}&rdquo;
                  </p>
                </div>
                <div className="mt-6 border-t border-[#e8e4dc] pt-4 text-xs">
                  <p className="font-semibold text-[#1a1a1a]">
                    {review.customerName}
                  </p>
                  <p className="text-[#9a9896]">Hello Store {review.branch}</p>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {open && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
          <div className="w-full max-w-md rounded-2xl border border-[#e8e4dc] bg-white p-6 shadow-xl">
            <div className="flex items-center justify-between">
              <h3 className="font-display text-xl font-semibold text-[#1a1a1a]">
                Share your experience
              </h3>
              <button
                type="button"
                onClick={() => setOpen(false)}
                className="rounded-lg p-1.5 text-[#6b6866] hover:bg-[#f7f5f1]"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            {submitted ? (
              <div className="mt-6 space-y-4">
                <p className="rounded-xl bg-[#f7f5f1] p-4 text-sm text-[#1a1a1a]">
                  Thank you! Your review has been submitted and is awaiting
                  approval.
                </p>
                <button
                  type="button"
                  onClick={() => setOpen(false)}
                  className="w-full rounded-full bg-[#141210] py-2.5 text-sm font-medium text-white"
                >
                  Close
                </button>
              </div>
            ) : (
              <form onSubmit={handleSubmit} className="mt-5 space-y-4">
                <div>
                  <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                    Your Name *
                  </label>
                  <input
                    type="text"
                    required
                    value={customerName}
                    onChange={(e) => setCustomerName(e.target.value)}
                    placeholder="e.g. Arjun Nair"
                    className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                      Branch
                    </label>
                    <select
                      value={branch}
                      onChange={(e) => setBranch(e.target.value)}
                      className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3 py-2.5 text-sm outline-none focus:border-[#8b7355]"
                    >
                      {BRANCHES.map((b) => (
                        <option key={b.name} value={b.name}>
                          {b.name}
                        </option>
                      ))}
                    </select>
                  </div>
                  <div>
                    <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                      Rating
                    </label>
                    <select
                      value={rating}
                      onChange={(e) => setRating(Number(e.target.value))}
                      className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3 py-2.5 text-sm outline-none focus:border-[#8b7355]"
                    >
                      {[5, 4, 3, 2, 1].map((n) => (
                        <option key={n} value={n}>
                          {n} Star{n > 1 ? "s" : ""}
                        </option>
                      ))}
                    </select>
                  </div>
                </div>

                <div>
                  <label className="mb-1.5 block text-[11px] font-semibold uppercase tracking-wider text-[#6b6866]">
                    Review *
                  </label>
                  <textarea
                    required
                    rows={3}
                    value={comment}
                    onChange={(e) => setComment(e.target.value)}
                    placeholder="Tell us about your device and store visit..."
                    className="w-full rounded-xl border border-[#e8e4dc] bg-[#f7f5f1] px-3.5 py-2.5 text-sm outline-none focus:border-[#8b7355]"
                  />
                </div>

                {error && <p className="text-xs text-red-600">{error}</p>}

                <button
                  type="submit"
                  disabled={submitting}
                  className="w-full rounded-full bg-[#8b7355] py-3 text-sm font-medium text-white transition-colors hover:bg-[#6d5942] disabled:opacity-60"
                >
                  {submitting ? "Submitting..." : "Submit Review"}
                </button>
              </form>
            )}
          </div>
        </div>
      )}
    </section>
  );
}
