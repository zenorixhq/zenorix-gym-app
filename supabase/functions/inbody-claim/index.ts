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
    const machineUserId = String(body?.machineUserId ?? body?.userID ?? "").trim();
    const userId = body?.userId ? String(body.userId) : null;
    const digits = normalizeDigits(rawPhone);
    const lookupId = machineUserId || digits;

    if (digits.length < 6) {
      return new Response(
        JSON.stringify({ ok: false, error: "Valid phone number is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const supabase = createClient(supabaseUrl, serviceKey);

    // Step A: Find existing scan matching phone digits (preferring unmatched, falling back to latest matched)
    const { data: candidateRows, error: queryErr } = await supabase
      .from("inbody_scans")
      .select("*")
      .order("scanned_at", { ascending: false })
      .limit(100);

    if (!queryErr && Array.isArray(candidateRows)) {
      const matchingRows = candidateRows.filter((r) => {
        const mDigits = normalizeDigits(String(r.machine_member_id ?? ""));
        return mDigits.length > 0 && (mDigits === digits || mDigits.endsWith(digits) || digits.endsWith(mDigits));
      });
      const matchedRow =
        matchingRows.find((r) => r.status === "unmatched") ?? matchingRows[0];

      if (matchedRow) {
        if (userId) {
          const { data: updated } = await supabase
            .from("inbody_scans")
            .update({ status: "matched", user_id: userId })
            .eq("id", matchedRow.id)
            .select()
            .single();
          return new Response(
            JSON.stringify({ ok: true, source: "db_claim", scan: updated ?? matchedRow }),
            { headers: { ...corsHeaders, "Content-Type": "application/json" } },
          );
        }
        return new Response(
          JSON.stringify({ ok: true, source: "db_lookup", scan: matchedRow }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }
    }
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

      let targetDatetime = body?.datetimes ? String(body.datetimes).trim() : "";

      const useById = Boolean(machineUserId);
      const dtEndpoint = useById ? "GetDatetimesByID" : "GetDatetimes";
      const dataEndpoint = useById ? "GetInBodyDataByID" : "GetInBodyData";
      const idPayload = useById ? { userID: lookupId } : { UserToken: digits };

      if (!targetDatetime && lookupId) {
        const dtRes = await fetch(`${baseUrl}/InBody/${dtEndpoint}`, {
          method: "POST",
          headers: lbHeaders,
          body: JSON.stringify(idPayload),
        });

        if (dtRes.ok) {
          const dtList = await dtRes.json().catch(() => []);
          if (Array.isArray(dtList) && dtList.length > 0) {
            if (body?.listOnly === true) {
              return new Response(
                JSON.stringify({ datetimes: dtList }),
                { headers: { ...corsHeaders, "Content-Type": "application/json" } },
              );
            }
            const sorted = dtList.map((d) => String(d)).sort();
            targetDatetime = sorted[sorted.length - 1];
          }
        }
      }

      const lbRes = await fetch(`${baseUrl}/InBody/${dataEndpoint}`, {
        method: "POST",
        headers: lbHeaders,
        body: JSON.stringify({
          ...idPayload,
          ...(targetDatetime ? { Datetimes: targetDatetime } : {}),
        }),
      });

      if (lbRes.ok) {
        const lbJson = await lbRes.json().catch(() => null);
        const item = Array.isArray(lbJson) ? lbJson[0] : lbJson;
        if (item && (item.Weight || item.WT || item.PBF || item.SMM)) {
          const weightVal = toNum(item.Weight ?? item.WT, 0);
          const muscleMass = toNum(item.SMM ?? item.SkeletalMuscleMass, 0);
          const tbwLiters = toNum(item.TBW ?? item.TotalBodyWater, 0);
          const waterPct =
            weightVal > 0 && tbwLiters > 0 && tbwLiters < weightVal
              ? Number(((tbwLiters / weightVal) * 100).toFixed(1))
              : toNum(item.TBW ?? item.TotalBodyWater, 58.0);
          const scanRow = {
            user_id: userId,
            machine_member_id: digits || lookupId,
            member_name: item.NAME ?? item.Name ?? item.UserName ?? null,
            source: "lookinbody_api",
            status: userId ? "matched" : "unmatched",
            weight: weightVal,
            body_fat_percent: toNum(item.PBF ?? item.PercentBodyFat, 0),
            muscle_mass: muscleMass,
            water_content: waterPct,
            skeletal_mass: toNum(item.SLM ?? item.SoftLeanMass, muscleMass > 0 ? muscleMass : 30.0),
            extra_metrics: {
              height_cm: toNum(item.Height ?? item.HT, 0),
              bmi: toNum(item.BMI, 0),
              bmr_kcal: Math.round(toNum(item.BMR, 0)),
              visceral_fat_level: Math.round(toNum(item.VFALevel ?? item.VFA_Level ?? item.VFL, 0)),
              inbody_score: Math.round(toNum(item.TOT_SCORE ?? item.InBodyScore ?? item.Score, 0)),
              total_body_water_kg: tbwLiters,
              protein_kg: toNum(item.PROTEIN, 0),
              mineral_kg: toNum(item.MINERAL, 0),
              body_fat_mass_kg: toNum(item.BFM, 0),
              lean_body_mass_kg: toNum(item.FFM, 0),
              waist_hip_ratio: toNum(item.WHR, 0),
              segmental_lean: {
                "Right Arm": toNum(item.LRA, 0),
                "Left Arm": toNum(item.LLA, 0),
                "Trunk": toNum(item.LT, 0),
                "Right Leg": toNum(item.LRL, 0),
                "Left Leg": toNum(item.LLL, 0),
              },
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
