import { NextRequest, NextResponse } from "next/server";
import { isAdminAuthenticated } from "@/lib/auth";
import { createHeroSlide, getHeroSlides } from "@/lib/db";

export async function GET(req: NextRequest) {
  const onlyActive = req.nextUrl.searchParams.get("all") !== "1";
  if (!onlyActive) {
    const authed = await isAdminAuthenticated();
    return NextResponse.json(await getHeroSlides(!authed));
  }
  return NextResponse.json(await getHeroSlides(true), {
    headers: { "Cache-Control": "public, s-maxage=60, stale-while-revalidate=300" },
  });
}

export async function POST(req: NextRequest) {
  if (!(await isAdminAuthenticated())) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }
  try {
    const body = await req.json();
    const slide = await createHeroSlide({
      order: Number(body.order ?? 0),
      title: String(body.title || ""),
      subtitle: String(body.subtitle || ""),
      imageUrl: String(body.imageUrl || "/images/hero-1.png"),
      active: body.active !== false,
    });
    return NextResponse.json(slide, { status: 201 });
  } catch {
    return NextResponse.json({ error: "Invalid request" }, { status: 400 });
  }
}
