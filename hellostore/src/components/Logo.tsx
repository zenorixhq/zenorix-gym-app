import React from "react";

interface LogoProps {
  variant?: "dark" | "light";
  className?: string;
}

export function Logo({ variant = "dark", className = "" }: LogoProps) {
  const isLight = variant === "light";
  return (
    <span className={`inline-flex items-center gap-2.5 select-none ${className}`}>
      <span
        className={`inline-flex h-8 w-8 items-center justify-center rounded-lg text-sm font-bold tracking-tight ${
          isLight
            ? "bg-[#8b7355] text-white"
            : "bg-[#141210] text-[#f7f5f1]"
        }`}
      >
        H
      </span>
      <span
        className={`font-display text-lg font-semibold tracking-tight ${
          isLight ? "text-white" : "text-[#1a1a1a]"
        }`}
      >
        Hello Store
      </span>
    </span>
  );
}
