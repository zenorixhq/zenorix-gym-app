import React from "react";
import { ArrowRight, Clock, MapPin, MessageCircle, Phone } from "lucide-react";
import { BRANCHES, buildWhatsappUrl } from "@/lib/constants";

export function BranchList() {
  return (
    <div className="grid grid-cols-1 gap-6 md:grid-cols-2 lg:grid-cols-3">
      {BRANCHES.map((branch) => {
        const waUrl = buildWhatsappUrl(
          branch.whatsapp,
          `Hi Hello Store ${branch.name}, I have an enquiry.`
        );
        return (
          <div
            key={branch.name}
            className="flex flex-col justify-between rounded-2xl border border-[#e8e4dc] bg-white p-7 transition-colors hover:border-[#c9b8a0]"
          >
            <div>
              <span className="text-xs font-semibold uppercase tracking-[0.2em] text-[#8b7355]">
                {branch.number}
              </span>
              <h2 className="mt-2 font-display text-2xl font-semibold text-[#1a1a1a]">
                {branch.name}
              </h2>

              <div className="mt-5 space-y-3 text-sm text-[#6b6866]">
                <p className="flex items-start gap-2.5">
                  <MapPin className="mt-0.5 h-4 w-4 shrink-0 text-[#8b7355]" />
                  <span>{branch.address}</span>
                </p>
                <p className="flex items-start gap-2.5">
                  <Clock className="mt-0.5 h-4 w-4 shrink-0 text-[#8b7355]" />
                  <span>{branch.hours}</span>
                </p>
                <p className="flex items-center gap-2.5">
                  <Phone className="h-4 w-4 shrink-0 text-[#8b7355]" />
                  <a
                    href={`tel:${branch.phone.replace(/\s+/g, "")}`}
                    className="font-medium text-[#1a1a1a] hover:text-[#8b7355]"
                  >
                    {branch.phone}
                  </a>
                </p>
              </div>
            </div>

            <div className="mt-7 flex flex-wrap items-center justify-between gap-3 border-t border-[#e8e4dc] pt-5">
              <a
                href={waUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1.5 rounded-full bg-[#25D366] px-4 py-2 text-xs font-semibold text-white transition-opacity hover:opacity-90"
              >
                <MessageCircle className="h-3.5 w-3.5" />
                WhatsApp
              </a>
              <a
                href={branch.mapsUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1 text-xs font-semibold text-[#8b7355] hover:text-[#6d5942]"
              >
                Directions
                <ArrowRight className="h-3.5 w-3.5" />
              </a>
            </div>
          </div>
        );
      })}
    </div>
  );
}
