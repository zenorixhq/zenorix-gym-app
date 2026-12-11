import React from "react";
import Link from "next/link";
import { ArrowRight } from "lucide-react";
import { Product } from "@/lib/types";
import {
  buildWhatsappUrl,
  formatINR,
  getBranchWhatsapp,
} from "@/lib/constants";

interface ProductCardProps {
  product: Product;
  whatsappNumber: string;
  showEnquireButton?: boolean;
}

export function ProductCard({
  product,
  whatsappNumber,
  showEnquireButton = false,
}: ProductCardProps) {
  const image = product.images[0] || "/images/iphone-15-pro.jpg";
  const isUsed = product.condition === "used";
  const specs =
    product.specsLine ||
    [product.storage, product.color, product.batteryHealth]
      .filter(Boolean)
      .join(" · ");

  const targetPhone = getBranchWhatsapp(product.branch, whatsappNumber);
  const enquireUrl = buildWhatsappUrl(
    targetPhone,
    `Hi Hello Store${product.branch !== "All Branches" ? ` (${product.branch})` : ""}, I'm interested in ${product.modelName} (${specs}) listed at ${formatINR(product.price)}.`
  );

  return (
    <div className="group flex flex-col overflow-hidden rounded-2xl border border-[#e8e4dc] bg-white transition-all hover:border-[#c9b8a0] hover:shadow-sm">
      <Link
        href={`/products/${product.id}`}
        className="relative aspect-[4/3] overflow-hidden bg-[#f7f5f1]"
      >
        <img
          src={image}
          alt={product.modelName}
          className="h-full w-full object-cover transition-transform duration-500 group-hover:scale-[1.03]"
        />
        <div className="absolute left-3 top-3 flex flex-wrap items-center gap-1.5">
          <span
            className={`rounded-full px-2.5 py-1 text-[10px] font-semibold uppercase tracking-wider ${
              isUsed
                ? "bg-[#141210] text-white"
                : "bg-[#8b7355] text-white"
            }`}
          >
            {isUsed ? "PRE-OWNED" : "BRAND NEW"}
          </span>
          {product.warrantyMonths > 0 && (
            <span className="rounded-full border border-[#e8e4dc] bg-white/95 px-2.5 py-1 text-[10px] font-semibold uppercase tracking-wider text-[#1a1a1a]">
              {product.warrantyMonths} MO WARRANTY
            </span>
          )}
        </div>
      </Link>

      <div className="flex flex-1 flex-col justify-between p-5">
        <div>
          <Link href={`/products/${product.id}`}>
            <h3 className="font-display text-lg font-semibold tracking-tight text-[#1a1a1a] group-hover:text-[#8b7355]">
              {product.modelName}
            </h3>
          </Link>
          {specs && (
            <p className="mt-1 text-xs font-medium uppercase tracking-wide text-[#6b6866]">
              {specs}
            </p>
          )}
          <p className="mt-2 text-xs text-[#9a9896]">{product.branch}</p>
        </div>

        <div className="mt-5 flex items-center justify-between gap-3 border-t border-[#e8e4dc] pt-4">
          <span className="font-display text-xl font-semibold text-[#1a1a1a]">
            {formatINR(product.price)}
          </span>

          {showEnquireButton ? (
            <a
              href={enquireUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center rounded-full bg-[#25D366] px-4 py-2 text-xs font-semibold text-white transition-opacity hover:opacity-90"
            >
              Enquire
            </a>
          ) : (
            <Link
              href={`/products/${product.id}`}
              className="inline-flex items-center gap-1 text-xs font-semibold text-[#8b7355] transition-colors hover:text-[#6d5942]"
            >
              View <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          )}
        </div>
      </div>
    </div>
  );
}
