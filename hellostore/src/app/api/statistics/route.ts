import { NextRequest, NextResponse } from "next/server";
import { isAdminAuthenticated } from "@/lib/auth";
import { createStatistic, getStatistics } from "@/lib/db";

export async function GET() {
  return NextResponse.json(await getStatistics(), {
    headers: { "Cache-Control": "public, s-maxage=60, stale-while-revalidate=300" },
  });
}

export async function POST(req: NextRequest) {
  if (!(await isAdminAuthenticated())) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }
  try {
    const body = await req.json();
    if (!body.label || !body.value) {
      return NextResponse.json(
        { error: "Label and value are required" },
        { status: 400 }
      );
    }
    const stat = await createStatistic({
      label: String(body.label).trim(),
      value: String(body.value).trim(),
      order: Number(body.order ?? 0),
    });
    return NextResponse.json(stat, { status: 201 });
  } catch {
    return NextResponse.json({ error: "Invalid request" }, { status: 400 });
  }
}
