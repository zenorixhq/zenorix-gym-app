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
    const message = String(body?.message ?? "").trim();
    const context = body?.context ?? {};

    if (!message) {
      return new Response(
        JSON.stringify({ error: "message is required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const systemPrompt = [
      "You are the Unit 45 Fitness Mascot AI Coach — concise, encouraging, and action-oriented.",
      "Safety: Provide general fitness and nutrition guidance only. Refuse medical diagnoses, injury prescriptions, medication advice, or extreme caloric restriction.",
      "Return ONLY valid JSON with this schema:",
      "{",
      '  "reply": "Short 1-3 sentence coaching response with concrete numbers/units",',
      '  "mood": "idle or celebrating",',
      '  "action": {',
      '    "type": "none | create_routine | log_meal",',
      '    "title": "Optional routine title or food name",',
      '    "calories": 0,',
      '    "protein": 0,',
      '    "carbs": 0,',
      '    "fat": 0,',
      '    "mealType": "breakfast | lunch | dinner | snack",',
      '    "exercises": [{"title": "Pull-Ups", "sets": "3", "reps": "8-10", "weight": "BW", "muscle": "Back"}]',
      "  }",
      "}",
      `Member context: ${JSON.stringify(context)}`,
      `User message: ${message}`,
    ].join("\n");

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ role: "user", parts: [{ text: systemPrompt }] }],
          generationConfig: {
            temperature: 0.4,
            responseMimeType: "application/json",
          },
        }),
      },
    );

    if (!geminiRes.ok) {
      return new Response(
        JSON.stringify({ error: "Gemini API error" }),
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

    return new Response(JSON.stringify(parsed), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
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
