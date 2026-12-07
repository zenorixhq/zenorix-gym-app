// Supabase Edge Function: inbody-claim
// Claims an unmatched pre-signup InBody scan by phone number (or pulls from LookinBody API as fallback).

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function normalizeDigits(value: string): string {
  return value.replace(/\D/g, "").replace(/^0+/, "");
}

function toNum(v: unknown, fallback = 0): number {
  const n = typeof v === "number" ? v : parseFloat(String(v ?? ""));
  return Number.isFinite(n) ? n : fallback;
}

async function getLookinBodyJwt(
  baseUrl: string,
  account: string,
  apiKey: string,
): Promise<string> {
  try {
    const res = await fetch(`${baseUrl}/OAuthJWT/Token`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Account": account,
        "API-KEY": apiKey,
      },
      body: JSON.stringify({
        grantType: "client_credentials",
      }),
    });
    if (!res.ok) return "";
    const json = await res.json().catch(() => null);
    if (!json || typeof json !== "object") return "";
    return String(
      json.access_token ??
        json.AccessToken ??
        json.token ??
        json.jwt ??
        json.data?.access_token ??
        json.data?.token ??
        "",
    );
  } catch {
    return "";
  }
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json().catch(() => ({}));
    const rawPhone = String(body?.phone ?? "").trim();
    const userId = body?.userId ? String(body.userId) : null;
    const digits = normalizeDigits(rawPhone);

    if (digits.length < 6) {
      return new Response(
        JSON.stringify({ ok: false, error: "Valid phone number is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const supabase = createClient(supabaseUrl, serviceKey);

    // Step A: Claim existing unmatched pre-signup scan matching phone digits
    const { data: unmatchedRows, error: queryErr } = await supabase
      .from("inbody_scans")
      .select("*")
      .eq("status", "unmatched")
      .order("scanned_at", { ascending: false })
      .limit(50);

    if (!queryErr && Array.isArray(unmatchedRows)) {
      const matchedRow = unmatchedRows.find((r) => {
        const mDigits = normalizeDigits(String(r.machine_member_id ?? ""));
        return mDigits.length > 0 && (mDigits === digits || mDigits.endsWith(digits) || digits.endsWith(mDigits));
      });

      if (matchedRow) {
        const updatePayload: Record<string, unknown> = { status: "matched" };
        if (userId) updatePayload.user_id = userId;

        const { data: updated } = await supabase
          .from("inbody_scans")
          .update(updatePayload)
          .eq("id", matchedRow.id)
          .select("*")
          .maybeSingle();

        return new Response(
          JSON.stringify({ ok: true, source: "claimed_unmatched", scan: updated ?? matchedRow }),
          { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }
    }

    // Step B: LookinBody REST API Pull Fallback
    const apiKey = Deno.env.get("INBODY_API_KEY") ?? "";
    const account = Deno.env.get("INBODY_ACCOUNT") ?? "zenorix01";
    if (apiKey) {
      const isSandbox = apiKey.startsWith("test_");
      const baseUrl = isSandbox
        ? "https://asia.developers.lookinbody.com/sandbox"
        : "https://asia.developers.lookinbody.com";

      const jwt = await getLookinBodyJwt(baseUrl, account, apiKey);
      const lbHeaders: Record<string, string> = {
        "Content-Type": "application/json",
        "Account": account,
        "API-KEY": apiKey,
      };
      if (jwt) {
        lbHeaders["Authorization"] = `JWTBearer ${jwt}`;
      }

      const lbRes = await fetch(`${baseUrl}/InBody/GetInBodyData`, {
        method: "POST",
        headers: lbHeaders,
        body: JSON.stringify({
          UserToken: digits,
          ...(body?.datetimes ? { Datetimes: String(body.datetimes) } : {}),
        }),
      });

      if (lbRes.ok) {
        const lbJson = await lbRes.json().catch(() => null);
        const item = Array.isArray(lbJson) ? lbJson[0] : lbJson;
        if (item && (item.Weight || item.WT || item.PBF || item.SMM)) {
          const muscleMass = toNum(item.SMM ?? item.SkeletalMuscleMass, 0);
          const scanRow = {
            user_id: userId,
            machine_member_id: digits,
            member_name: item.Name ?? item.UserName ?? null,
            source: "lookinbody_api",
            status: userId ? "matched" : "unmatched",
            weight: toNum(item.Weight ?? item.WT, 0),
            body_fat_percent: toNum(item.PBF ?? item.PercentBodyFat, 0),
            muscle_mass: muscleMass,
            water_content: toNum(item.TBW ?? item.TotalBodyWater, 58.0),
            skeletal_mass: toNum(item.SLM ?? item.SoftLeanMass, muscleMass > 0 ? muscleMass : 30.0),
            extra_metrics: {
              height_cm: toNum(item.Height ?? item.HT, 0),
              bmi: toNum(item.BMI, 0),
              bmr: Math.round(toNum(item.BMR, 0)),
              visceral_fat: Math.round(toNum(item.VFA_Level ?? item.VFL, 0)),
              inbody_score: Math.round(toNum(item.InBodyScore ?? item.Score, 0)),
            },
            scanned_at: new Date().toISOString(),
            raw_payload: item,
          };

          const { data: inserted } = await supabase
            .from("inbody_scans")
            .insert(scanRow)
            .select("*")
            .maybeSingle();

          return new Response(
            JSON.stringify({ ok: true, source: "lookinbody_api", scan: inserted ?? scanRow }),
            { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
          );
        }
      }
    }

    return new Response(
      JSON.stringify({ ok: true, scan: null }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ ok: false, error: String(err) }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
