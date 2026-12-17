import { NextRequest, NextResponse } from "next/server";
import { isAdminAuthenticated } from "@/lib/auth";
import { createReview, getReviews } from "@/lib/db";

export async function GET(req: NextRequest) {
  const showAll = req.nextUrl.searchParams.get("all") === "1";
  if (showAll) {
    const authed = await isAdminAuthenticated();
    return NextResponse.json(await getReviews(!authed));
  }
  return NextResponse.json(await getReviews(true), {
    headers: { "Cache-Control": "public, s-maxage=60, stale-while-revalidate=300" },
  });
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    if (!body.customerName || !body.comment) {
      return NextResponse.json(
        { error: "Name and review comment are required" },
        { status: 400 }
      );
    }
    const review = await createReview({
      customerName: String(body.customerName).trim(),
      branch: String(body.branch || "Kochi"),
      rating: Math.min(5, Math.max(1, Number(body.rating || 5))),
      comment: String(body.comment).trim(),
    });
    return NextResponse.json(review, { status: 201 });
  } catch {
    return NextResponse.json({ error: "Invalid request" }, { status: 400 });
  }
}
