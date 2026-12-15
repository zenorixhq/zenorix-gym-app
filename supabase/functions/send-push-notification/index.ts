import { serve } from "https://deno.land/std@0.208.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function base64UrlEncode(data: Uint8Array | string): string {
  const bytes =
    typeof data === "string" ? new TextEncoder().encode(data) : data;
  let binary = "";
  for (let i = 0; i < bytes.length; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

async function getFcmAccessToken(serviceAccount: {
  client_email: string;
  private_key: string;
}): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = base64UrlEncode(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claim = base64UrlEncode(
    JSON.stringify({
      iss: serviceAccount.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: "https://oauth2.googleapis.com/token",
      exp: now + 3600,
      iat: now,
    }),
  );

  const pem = serviceAccount.private_key
    .replace(/-----BEGIN PRIVATE KEY-----/, "")
    .replace(/-----END PRIVATE KEY-----/, "")
    .replace(/\s+/g, "");
  const keyBytes = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const cryptoKey = await crypto.subtle.importKey(
    "pkcs8",
    keyBytes.buffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );

  const sig = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    cryptoKey,
    new TextEncoder().encode(`${header}.${claim}`),
  );
  const jwt = `${header}.${claim}.${base64UrlEncode(new Uint8Array(sig))}`;

  const tokenRes = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });
  const tokenJson = await tokenRes.json();
  if (!tokenJson.access_token) {
    throw new Error(`OAuth token error: ${JSON.stringify(tokenJson)}`);
  }
  return tokenJson.access_token;
}

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const rawSa = Deno.env.get("FCM_SERVICE_ACCOUNT_JSON");
    if (!rawSa) {
      return new Response(
        JSON.stringify({ error: "FCM_SERVICE_ACCOUNT_JSON not configured" }),
        {
          status: 503,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const sa = JSON.parse(rawSa);
    const projectId = sa.project_id as string;
    const body = await req.json().catch(() => ({}));
    const title = String(body?.title ?? "Unit 45 Fitness").trim();
    const messageBody = String(body?.body ?? "").trim();
    const target = String(body?.target ?? "all");
    const targetValue = body?.targetValue ? String(body.targetValue) : null;
    const extraData =
      body?.data && typeof body.data === "object" ? body.data : {};

    if (!messageBody) {
      return new Response(
        JSON.stringify({ error: "body is required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    );

    let tokens: string[] = [];
    if (target === "user" && targetValue) {
      const { data } = await supabase
        .from("device_push_tokens")
        .select("fcm_token")
        .eq("user_id", targetValue);
      tokens = (data ?? []).map((r) => String(r.fcm_token));
    } else if (target === "role" && targetValue) {
      const { data: profiles } = await supabase
        .from("profiles")
        .select("id")
        .eq("role", targetValue);
      const ids = (profiles ?? []).map((p) => p.id);
      if (ids.length > 0) {
        const { data } = await supabase
          .from("device_push_tokens")
          .select("fcm_token")
          .in("user_id", ids);
        tokens = (data ?? []).map((r) => String(r.fcm_token));
      }
    } else {
      const { data } = await supabase
        .from("device_push_tokens")
        .select("fcm_token")
        .limit(500);
      tokens = (data ?? []).map((r) => String(r.fcm_token));
    }

    const uniqueTokens = [...new Set(tokens.filter(Boolean))];
    if (uniqueTokens.length === 0) {
      return new Response(
        JSON.stringify({ ok: true, sent: 0, note: "No registered device tokens" }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const accessToken = await getFcmAccessToken(sa);
    let sent = 0;
    const failures: string[] = [];

    for (const token of uniqueTokens) {
      const fcmRes = await fetch(
        `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token,
              notification: { title, body: messageBody },
              data: Object.fromEntries(
                Object.entries(extraData).map(([k, v]) => [k, String(v)]),
              ),
            },
          }),
        },
      );
      if (fcmRes.ok) {
        sent++;
      } else {
        failures.push(await fcmRes.text());
      }
    }

    return new Response(
      JSON.stringify({ ok: true, sent, total: uniqueTokens.length, failures }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({
        error: err instanceof Error ? err.message : "Unknown error",
      }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});
