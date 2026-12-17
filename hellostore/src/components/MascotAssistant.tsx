"use client";

import React, { useEffect, useRef, useState } from "react";
import Link from "next/link";
import { Send, X, ArrowUpRight } from "lucide-react";

type MascotMood = "idle" | "thinking" | "speaking" | "celebrating";

interface ProductSuggestion {
  id: string;
  modelName: string;
  specsLine: string;
  price: number;
  branch: string;
}

interface ChatMessage {
  isUser: boolean;
  text: string;
  products?: ProductSuggestion[];
}

const PROACTIVE_PROMPTS = [
  {
    title: "Best iPhone under ₹75,000",
    subtitle: "Compare battery health & warranty",
    prompt: "What is the best iPhone available right now?",
  },
  {
    title: "Warranty & Checking Policy",
    subtitle: "1-month checking + 2-year service",
    prompt: "How does Hello Store warranty work?",
  },
  {
    title: "Kochi Showroom Stock",
    subtitle: "See devices ready in Kochi",
    prompt: "Which Apple devices are available in Kochi?",
  },
];

export default function MascotAssistant() {
  const [open, setOpen] = useState(false);
  const [mood, setMood] = useState<MascotMood>("idle");
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [input, setInput] = useState("");
  const [loading, setLoading] = useState(false);
  const [isLiveAi, setIsLiveAi] = useState<boolean | null>(null);
  const [streamedChars, setStreamedChars] = useState(0);
  const timerRef = useRef<ReturnType<typeof setInterval> | null>(null);

  useEffect(() => {
    return () => {
      if (timerRef.current) clearInterval(timerRef.current);
    };
  }, []);

  const streamText = (fullText: string, endMood: MascotMood) => {
    if (timerRef.current) clearInterval(timerRef.current);
    setStreamedChars(0);
    setMood("speaking");

    let count = 0;
    timerRef.current = setInterval(() => {
      count = Math.min(count + 2, fullText.length);
      setStreamedChars(count);
      if (count >= fullText.length) {
        if (timerRef.current) clearInterval(timerRef.current);
        setMood(endMood);
      }
    }, 16);
  };

  const sendPrompt = async (text: string) => {
    const clean = text.trim();
    if (!clean || loading) return;
    setInput("");
    setMessages((prev) => [...prev, { isUser: true, text: clean }]);
    setLoading(true);
    setMood("thinking");

    try {
      const res = await fetch("/api/assistant", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ message: clean }),
      });
      const data = await res.json();
      const reply = String(
        data?.reply ?? "Let me know which Apple device you're looking for!",
      );
      setIsLiveAi(Boolean(data?.isLiveAi));
      setMessages((prev) => [
        ...prev,
        {
          isUser: false,
          text: reply,
          products: Array.isArray(data?.products) ? data.products : [],
        },
      ]);
      setLoading(false);
      streamText(
        reply,
        data?.mood === "celebrating" ? "celebrating" : "idle",
      );
    } catch {
      setLoading(false);
      setMood("idle");
      setMessages((prev) => [
        ...prev,
        {
          isUser: false,
          text: "Could not reach the assistant right now. Please try again.",
        },
      ]);
    }
  };

  const orbScale =
    mood === "thinking"
      ? "scale-95 animate-pulse"
      : mood === "speaking"
        ? "scale-105 animate-pulse"
        : mood === "celebrating"
          ? "scale-110"
          : "scale-100";

  return (
    <>
      {/* Floating Living Orb Dot (bottom-right) */}
      <button
        type="button"
        aria-label="Open Hello Store AI Concierge"
        onClick={() => setOpen((v) => !v)}
        className="fixed bottom-24 right-5 z-50 flex h-13 w-13 items-center justify-center rounded-full shadow-lg transition-transform hover:scale-105 focus:outline-none"
        style={{
          background:
            "radial-gradient(circle at 32% 30%, #a78bfa 0%, #5b21b6 55%, #171523 100%)",
          boxShadow: "0 8px 24px rgba(91, 33, 182, 0.35)",
        }}
      >
        <span className="h-3.5 w-3.5 rounded-full bg-white/40 blur-[2px] -translate-x-1.5 -translate-y-1.5" />
      </button>

      {open && (
        <div className="fixed bottom-24 right-5 z-50 flex h-[540px] w-[360px] max-w-[calc(100vw-2rem)] flex-col overflow-hidden rounded-3xl border border-[#e5e5ea] bg-[#f7f5f1] shadow-2xl">
          {/* Header */}
          <div className="flex items-center justify-between border-b border-[#e5e5ea] bg-white px-4 py-3">
            <div className="flex items-center gap-2">
              <span className="text-sm font-semibold text-[#1a1a1a]">
                Hello Store Concierge
              </span>
              {isLiveAi !== null && (
                <span
                  className={`rounded-full px-2 py-0.5 text-[10px] font-semibold ${
                    isLiveAi
                      ? "bg-emerald-50 text-emerald-700"
                      : "bg-zinc-100 text-zinc-600"
                  }`}
                >
                  {isLiveAi ? "Gemini AI" : "Catalog Mode"}
                </span>
              )}
            </div>
            <button
              type="button"
              aria-label="Close assistant"
              onClick={() => setOpen(false)}
              className="rounded-full p-1 text-zinc-500 hover:bg-zinc-100"
            >
              <X className="h-4 w-4" />
            </button>
          </div>

          {/* Living Orb Stage */}
          <div className="flex flex-col items-center justify-center border-b border-[#e5e5ea] bg-white py-4">
            <div
              className={`relative h-16 w-16 rounded-full transition-all duration-300 ${orbScale}`}
              style={{
                background:
                  mood === "thinking"
                    ? "radial-gradient(circle at 30% 30%, #93c5fd 0%, #7c3aed 55%, #1e1b4b 100%)"
                    : "radial-gradient(circle at 30% 30%, #c4b5fd 0%, #6d28d9 55%, #171523 100%)",
                boxShadow: "0 10px 26px rgba(109, 40, 217, 0.28)",
              }}
            >
              <span className="absolute left-3 top-2.5 h-4 w-4 rounded-full bg-white/35 blur-[3px]" />
            </div>
            <span className="mt-2 text-xs font-medium text-[#6d28d9]">
              {mood === "thinking"
                ? "Checking store inventory..."
                : mood === "speaking"
                  ? "Responding..."
                  : mood === "celebrating"
                    ? "Found matches!"
                    : "Ask about iPhones, MacBooks & warranty"}
            </span>
          </div>

          {/* Body: Proactive Cards or Streamed Replies */}
          <div className="flex-1 space-y-3 overflow-y-auto p-4">
            {messages.length === 0 ? (
              <div className="space-y-2.5">
                <p className="text-[11px] font-semibold tracking-wider text-zinc-500">
                  SUGGESTED FOR YOU
                </p>
                {PROACTIVE_PROMPTS.map((item) => (
                  <button
                    key={item.title}
                    type="button"
                    onClick={() => sendPrompt(item.prompt)}
                    className="flex w-full items-center justify-between rounded-2xl border border-[#e5e5ea] bg-white p-3 text-left transition hover:border-[#7c3aed]"
                  >
                    <div>
                      <p className="text-sm font-semibold text-[#1a1a1a]">
                        {item.title}
                      </p>
                      <p className="text-xs text-[#6d28d9]">{item.subtitle}</p>
                    </div>
                    <ArrowUpRight className="h-4 w-4 text-zinc-400" />
                  </button>
                ))}
              </div>
            ) : (
              messages.map((m, idx) => {
                const isLastAi = !m.isUser && idx === messages.length - 1;
                const text =
                  isLastAi && mood === "speaking"
                    ? m.text.slice(0, streamedChars)
                    : m.text;
                return (
                  <div
                    key={idx}
                    className={`flex flex-col ${
                      m.isUser ? "items-end" : "items-start"
                    }`}
                  >
                    <div
                      className={`max-w-[85%] rounded-2xl px-3.5 py-2.5 text-sm leading-relaxed ${
                        m.isUser
                          ? "bg-[#1a1a1a] text-white"
                          : "border border-[#e5e5ea] bg-white text-[#1a1a1a]"
                      }`}
                    >
                      {text}
                    </div>
                    {!m.isUser &&
                      m.products &&
                      m.products.length > 0 &&
                      (!isLastAi || mood !== "speaking") && (
                        <div className="mt-2 w-full space-y-1.5">
                          {m.products.map((p) => (
                            <Link
                              key={p.id}
                              href={`/products/${p.id}`}
                              onClick={() => setOpen(false)}
                              className="flex items-center justify-between rounded-xl border border-[#e5e5ea] bg-white px-3 py-2 text-xs hover:border-[#7c3aed]"
                            >
                              <div>
                                <p className="font-semibold text-[#1a1a1a]">
                                  {p.modelName}
                                </p>
                                <p className="text-[11px] text-zinc-500">
                                  ₹{p.price.toLocaleString("en-IN")} · {p.branch}
                                </p>
                              </div>
                              <ArrowUpRight className="h-3.5 w-3.5 text-[#7c3aed]" />
                            </Link>
                          ))}
                        </div>
                      )}
                  </div>
                );
              })
            )}
          </div>

          {/* Input */}
          <form
            onSubmit={(e) => {
              e.preventDefault();
              sendPrompt(input);
            }}
            className="flex items-center gap-2 border-t border-[#e5e5ea] bg-white p-3"
          >
            <input
              value={input}
              onChange={(e) => setInput(e.target.value)}
              placeholder="Ask about devices, prices, branches..."
              className="flex-1 rounded-xl border border-[#e5e5ea] px-3 py-2 text-sm text-[#1a1a1a] outline-none focus:border-[#7c3aed]"
            />
            <button
              type="submit"
              disabled={loading}
              aria-label="Send message"
              className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#1a1a1a] text-white disabled:opacity-50"
            >
              <Send className="h-4 w-4" />
            </button>
          </form>
        </div>
      )}
    </>
  );
}
