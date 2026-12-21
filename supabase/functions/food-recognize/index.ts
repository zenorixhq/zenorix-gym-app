import { serve } from "https://deno.land/std@0.208.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const ALLOWED_MIME_TYPES = new Set([
  "image/jpeg",
  "image/jpg",
  "image/png",
  "image/webp",
]);

const MAX_BASE64_LENGTH = 4 * 1024 * 1024; // ~3 MB binary image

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
    const rawBase64 = String(body?.imageBase64 ?? "").trim();
    const rawMime = String(body?.mimeType ?? "image/jpeg").trim().toLowerCase();
    const hint = String(body?.hint ?? "").trim();

    if (!rawBase64) {
      return new Response(
        JSON.stringify({ error: "imageBase64 is required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // Strip optional data URL prefix if caller included one
    const imageBase64 = rawBase64.includes(",")
      ? rawBase64.split(",").pop()!.trim()
      : rawBase64;

    if (imageBase64.length > MAX_BASE64_LENGTH) {
      return new Response(
        JSON.stringify({
          error: "Image is too large. Please use a smaller photo.",
        }),
        {
          status: 413,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const normalizedMime = rawMime === "image/jpg" ? "image/jpeg" : rawMime;
    const mimeType = ALLOWED_MIME_TYPES.has(normalizedMime)
      ? normalizedMime
      : "image/jpeg";

    const promptLines = [
      "You are a nutrition vision assistant for Unit 45 Fitness.",
      "Analyze the photo and identify all visible food items and realistic portion sizes.",
      "You are strong at Indian & Kerala cuisine (dosa, idli, puttu, appam, rice, sambar, curries, parotta, biryani, chutney, avial, egg roast) as well as global gym meals (chicken breast, oats, eggs, protein shakes, salads, sandwiches).",
      "Safety: Provide general nutrition estimates only. Never provide medical diagnoses.",
      "If the photo does not clearly contain food or drink, set isFood to false and items to [].",
      "Return ONLY valid JSON matching this exact schema:",
      "{",
      '  "isFood": true,',
      '  "mealName": "Short descriptive meal title",',
      '  "confidence": "high | medium | low",',
      '  "notes": "Brief 1-sentence portion estimate note",',
      '  "items": [',
      "    {",
      '      "name": "Food item name",',
      '      "servingSize": 150,',
      '      "servingUnit": "g",',
      '      "calories": 240,',
      '      "protein": 20,',
      '      "carbs": 18,',
      '      "fat": 9',
      "    }",
      "  ]",
      "}",
      "Rules: All numeric values must be non-negative numbers. Keep item names concise.",
    ];

    if (hint) {
      promptLines.push(`User hint: ${hint}`);
    }

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            {
              role: "user",
              parts: [
                { text: promptLines.join("\n") },
                {
                  inlineData: {
                    mimeType,
                    data: imageBase64,
                  },
                },
              ],
            },
          ],
          generationConfig: {
            temperature: 0.2,
            responseMimeType: "application/json",
          },
        }),
      },
    );

    if (!geminiRes.ok) {
      const errText = await geminiRes.text().catch(() => "");
      return new Response(
        JSON.stringify({
          error: "Gemini vision API error",
          detail: errText.slice(0, 300),
        }),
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
