import { serve } from "https://deno.land/std@0.208.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const apiKey = Deno.env.get("GEMINI_API_KEY");
    if (!apiKey) {
      return new Response(
        JSON.stringify({ error: "GEMINI_API_KEY not configured" }),
        {
          status: 503,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const body = await req.json().catch(() => ({}));
    const current = body?.current;
    const previous = body?.previous ?? null;

    if (!current || typeof current !== "object") {
      return new Response(
        JSON.stringify({ error: "Missing current InBody scan payload" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const prompt = [
      "You are Unit 45 Fitness's AI Body Composition Coach.",
      "Analyze the member's InBody scan JSON (and previous scan if provided) and return a concise, encouraging, non-medical coaching summary.",
      "Return ONLY valid JSON matching this exact schema:",
      "{",
      '  "headline": "1 crisp sentence summarizing overall status or change since previous scan",',
      '  "overallScoreLabel": "One of: Goal Zone, Recomp Progress, Steady Progress, Needs Focus",',
      '  "strengths": ["2 to 3 specific positive takeaways with numbers"],',
      '  "focusAreas": ["2 to 3 specific areas to improve with numbers"],',
      '  "actionPlan": ["3 concrete nutrition, training, and hydration steps"]',
      "}",
      `Current scan: ${JSON.stringify(current)}`,
      previous ? `Previous scan: ${JSON.stringify(previous)}` : "Previous scan: none",
    ].join("\n");

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ role: "user", parts: [{ text: prompt }] }],
          generationConfig: {
            temperature: 0.4,
            responseMimeType: "application/json",
          },
        }),
      },
    );

    if (!geminiRes.ok) {
      const errText = await geminiRes.text();
      return new Response(
        JSON.stringify({ error: "Gemini API error", detail: errText }),
        {
          status: 502,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const geminiJson = await geminiRes.json();
    const rawText =
      geminiJson?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
    const parsed = JSON.parse(rawText);

    return new Response(
      JSON.stringify({
        ...parsed,
        isAiGenerated: true,
      }),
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
