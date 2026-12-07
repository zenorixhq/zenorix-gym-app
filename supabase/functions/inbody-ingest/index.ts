// Supabase Edge Function: inbody-ingest
// Accepts normalized or Lookin'Body Web scan payloads and routes them to public.inbody_scans.

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-inbody-secret",
};

function normalizeDigits(value: string): string {
  return value.replace(/\D/g, "").replace(/^0+/, "");
}

function toNum(v: unknown, fallback = 0): number {
  const n = typeof v === "number" ? v : parseFloat(String(v ?? ""));
  return Number.isFinite(n) ? n : fallback;
}

function parseScannedAt(v: unknown): string {
  const s = String(v ?? "").trim();
  const m = /^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})$/.exec(s);
  if (m) {
    return `${m[1]}-${m[2]}-${m[3]}T${m[4]}:${m[5]}:${m[6]}Z`;
  }
  const d = s ? new Date(s) : new Date();
  return Number.isNaN(d.getTime()) ? new Date().toISOString() : d.toISOString();
}

async function getLookinBodyJwt(
  baseUrl: string,
  account: string,
  apiKey: string,
): Promise<{ jwt: string; jwtStatus: number; jwtBody: string }> {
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
    const text = await res.text().catch(() => "");
    if (!res.ok) {
      return { jwt: "", jwtStatus: res.status, jwtBody: text.slice(0, 300) };
    }
    const json = JSON.parse(text || "null");
    if (!json || typeof json !== "object") {
      return { jwt: "", jwtStatus: res.status, jwtBody: text.slice(0, 300) };
    }
    const jwt = String(
      json.access_token ??
        json.AccessToken ??
        json.token ??
        json.jwt ??
        json.data?.access_token ??
        json.data?.token ??
        "",
    );
    return { jwt, jwtStatus: res.status, jwtBody: text.slice(0, 300) };
  } catch (e) {
    return { jwt: "", jwtStatus: 0, jwtBody: String(e) };
  }
}

serve(async (req) => {
  if (req.method === "OPTIONS" || req.method === "GET" || req.method === "HEAD") {
    return new Response(JSON.stringify({ ok: true }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    const expectedSecret =
      Deno.env.get("INBODY_WEBHOOK_SECRET") ??
      Deno.env.get("INBODY_INGEST_SECRET") ??
      "";
    const providedSecret = req.headers.get("x-inbody-secret") ?? "";
    const authHeader = req.headers.get("authorization") ?? "";

    if (
      expectedSecret &&
      providedSecret !== expectedSecret &&
      !authHeader.startsWith("Bearer ")
    ) {
      return new Response(
        JSON.stringify({ ok: false, error: "Unauthorized" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const body = await req.json().catch(() => ({}));
    if (
      !body ||
      Object.keys(body).length === 0 ||
      body?.Account === "inbodydemo" ||
      body?.EquipSerial === "CC71700163"
    ) {
      return new Response(
        JSON.stringify({ ok: true, test: true, message: "Webhook connected" }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    const records = Array.isArray(body?.records) ? body.records : [body];

    const { data: usersPage } = await adminClient.auth.admin.listUsers({
      perPage: 1000,
    });
    const users = usersPage?.users ?? [];

    const inserted = [];
    const debugInfo: Record<string, unknown>[] = [];
    const lbApiKey = Deno.env.get("INBODY_API_KEY") ?? "";
    const lbAccount = Deno.env.get("INBODY_ACCOUNT") ?? "zenorix01";

    for (const rawItem of records) {
      let raw: Record<string, unknown> =
        typeof rawItem === "object" && rawItem !== null
          ? { ...(rawItem as Record<string, unknown>) }
          : {};

      const rawId = String(
        raw.TelHP ??
          raw.machine_member_id ??
          raw.UserID ??
          raw.ID ??
          raw.phone ??
          raw.email ??
          "",
      ).trim();

      // If LookinBody sent a metadata-only webhook (no Weight/PBF/SMM), pull metrics from LookinBody GetInBodyData API
      const hasInlineMetrics =
        raw.weight !== undefined ||
        raw.Weight !== undefined ||
        raw.WT !== undefined ||
        raw.body_fat_percent !== undefined ||
        raw.PBF !== undefined ||
        raw.muscle_mass !== undefined ||
        raw.SMM !== undefined;

      if (!hasInlineMetrics && lbApiKey && rawId) {
        const isSandbox = lbApiKey.startsWith("test_");
        const baseUrl = isSandbox
          ? "https://asia.developers.lookinbody.com/sandbox"
          : "https://asia.developers.lookinbody.com";

        try {
          const { jwt, jwtStatus, jwtBody } = await getLookinBodyJwt(baseUrl, lbAccount, lbApiKey);
          const lbHeaders: Record<string, string> = {
            "Content-Type": "application/json",
            "Account": lbAccount,
            "API-KEY": lbApiKey,
          };
          if (jwt) {
            lbHeaders["Authorization"] = `JWTBearer ${jwt}`;
          }

          const lbRes = await fetch(`${baseUrl}/InBody/GetInBodyData`, {
            method: "POST",
            headers: lbHeaders,
            body: JSON.stringify({
              UserToken: String(raw.TelHP ?? raw.UserID ?? rawId),
              Datetimes: String(raw.TestDatetimes ?? raw.Datetimes ?? ""),
            }),
          });
          const lbText = await lbRes.text().catch(() => "");
          debugInfo.push({
            hasApiKey: true,
            lbAccount,
            hasJwt: Boolean(jwt),
            jwtStatus,
            jwtBody,
            lbStatus: lbRes.status,
            lbBody: lbText.slice(0, 300),
          });
          if (lbRes.ok) {
            const lbJson = JSON.parse(lbText || "null");
            const item = Array.isArray(lbJson) ? lbJson[0] : lbJson;
            if (item && typeof item === "object") {
              raw = { ...raw, ...(item as Record<string, unknown>) };
            }
          } else {
            console.log("LookinBody GetInBodyData failed:", lbRes.status, lbText);
          }
        } catch (lbErr) {
          debugInfo.push({ error: String(lbErr) });
          console.error("LookinBody GetInBodyData fetch error:", lbErr);
        }
      } else if (!hasInlineMetrics) {
        debugInfo.push({ skipped: true, hasApiKey: Boolean(lbApiKey), lbAccount, rawId });
        console.log("LookinBody pull skipped:", { hasApiKey: Boolean(lbApiKey), rawId });
      }

      const digits = normalizeDigits(rawId);
      const lowerId = rawId.toLowerCase();

      const matchedUser = users.find((u) => {
        const meta = u.user_metadata ?? {};
        const uPhone = normalizeDigits(String(u.phone ?? meta.phone ?? ""));
        const uMemberId = String(meta.member_id ?? "").trim().toLowerCase();
        const uEmail = String(u.email ?? "").trim().toLowerCase();
        if (digits.length >= 7 && uPhone.endsWith(digits.slice(-10))) return true;
        if (lowerId && (uEmail === lowerId || uMemberId === lowerId)) return true;
        return false;
      });

      const weight = toNum(raw.weight ?? raw.Weight ?? raw.WT);
      const bodyFat = toNum(
        raw.body_fat_percent ?? raw.PBF ?? raw.PercentBodyFat,
      );
      const muscleMass = toNum(
        raw.muscle_mass ?? raw.SMM ?? raw.SkeletalMuscleMass,
      );
      const waterContent = toNum(
        raw.water_content ?? raw.TBW ?? raw.TotalBodyWater,
        58.0,
      );
      const skeletalMass = toNum(
        raw.skeletal_mass ?? raw.SLM ?? raw.SoftLeanMass ?? muscleMass,
        30.0,
      );

      const extraMetrics = {
        visceral_fat: toNum(raw.visceral_fat ?? raw.VFL ?? raw.VisceralFatLevel),
        bmr: toNum(raw.bmr ?? raw.BMR),
        inbody_score: toNum(raw.inbody_score ?? raw.InBodyScore ?? raw.Score),
        bmi: toNum(raw.bmi ?? raw.BMI),
        ...(typeof raw.extra_metrics === "object" && raw.extra_metrics
          ? raw.extra_metrics
          : {}),
      };

      const { data, error } = await adminClient
        .from("inbody_scans")
        .insert({
          user_id: matchedUser?.id ?? null,
          machine_member_id: rawId,
          member_name:
            raw.member_name ??
            raw.Name ??
            matchedUser?.user_metadata?.full_name ??
            null,
          source: String(raw.source ?? "lookinbody_web"),
          status: matchedUser ? "matched" : "unmatched",
          weight,
          body_fat_percent: bodyFat,
          muscle_mass: muscleMass,
          water_content: waterContent,
          skeletal_mass: skeletalMass,
          extra_metrics: extraMetrics,
          raw_payload: raw,
          scanned_at: parseScannedAt(raw.scanned_at ?? raw.TestDatetimes),
        })
        .select()
        .single();

      if (error) throw error;
      inserted.push(data);
    }

    return new Response(
      JSON.stringify({ ok: true, count: inserted.length, scans: inserted, debug: debugInfo }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ ok: false, error: String(err) }),
      { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
