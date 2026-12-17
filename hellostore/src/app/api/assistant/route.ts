import { NextRequest, NextResponse } from "next/server";
import { getProducts } from "@/lib/db";

export async function POST(req: NextRequest) {
  try {
    const body = await req.json().catch(() => ({}));
    const message = String(body?.message ?? "").trim();
    if (!message) {
      return NextResponse.json(
        { error: "Message is required" },
        { status: 400 },
      );
    }

    const catalog = await getProducts(true);
    const compactCatalog = catalog.slice(0, 30).map((p) => ({
      id: p.id,
      modelName: p.modelName,
      category: p.category,
      condition: p.condition,
      specsLine: p.specsLine,
      price: p.price,
      branch: p.branch,
      warrantyMonths: p.warrantyMonths,
    }));

    const apiKey = process.env.GEMINI_API_KEY;
    if (apiKey) {
      const prompt = [
        "You are Hello Store's friendly Apple Device Concierge across Kerala (Kochi, Calicut, Trivandrum, Thrissur, Kottayam).",
        "Answer concisely in 1-3 sentences using Indian Rupees (₹). Recommend matching devices from the catalog by returning their exact IDs.",
        "Return ONLY valid JSON matching:",
        "{",
        '  "reply": "Short helpful answer",',
        '  "mood": "idle or celebrating",',
        '  "recommendedIds": ["id1", "id2"]',
        "}",
        `Active Catalog: ${JSON.stringify(compactCatalog)}`,
        `Customer Question: ${message}`,
      ].join("\n");

      const res = await fetch(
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

      if (res.ok) {
        const json = await res.json();
        const rawText =
          json?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
        const parsed = JSON.parse(rawText);
        const recIds: string[] = Array.isArray(parsed.recommendedIds)
          ? parsed.recommendedIds.map(String)
          : [];
        const matched = catalog
          .filter((p) => recIds.includes(p.id))
          .slice(0, 3)
          .map((p) => ({
            id: p.id,
            modelName: p.modelName,
            specsLine: p.specsLine,
            price: p.price,
            branch: p.branch,
          }));

        return NextResponse.json({
          reply: String(parsed.reply ?? "Here are our best matches for you."),
          mood:
            parsed.mood === "celebrating" || matched.length > 0
              ? "celebrating"
              : "idle",
          isLiveAi: true,
          products: matched,
        });
      }
    }

    // Smart catalog fallback when GEMINI_API_KEY is not set locally
    const lower = message.toLowerCase();
    const matches = catalog
      .filter(
        (p) =>
          p.modelName.toLowerCase().includes(lower) ||
          p.category.toLowerCase().includes(lower) ||
          p.branch.toLowerCase().includes(lower) ||
          lower.includes(p.category.toLowerCase()),
      )
      .slice(0, 2);

    const picked = matches.length > 0 ? matches : catalog.slice(0, 2);
    return NextResponse.json({
      reply:
        picked.length > 0
          ? `We have ${picked.map((p) => `${p.modelName} (₹${p.price.toLocaleString("en-IN")})`).join(" and ")} available with warranty across our Kerala showrooms.`
          : "All Hello Store Apple devices come with checking and service warranty across our 5 Kerala branches.",
      mood: picked.length > 0 ? "celebrating" : "idle",
      isLiveAi: false,
      products: picked.map((p) => ({
        id: p.id,
        modelName: p.modelName,
        specsLine: p.specsLine,
        price: p.price,
        branch: p.branch,
      })),
    });
  } catch (err) {
    return NextResponse.json(
      { error: err instanceof Error ? err.message : "Assistant error" },
      { status: 500 },
    );
  }
}
