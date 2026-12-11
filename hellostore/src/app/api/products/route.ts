import { NextRequest, NextResponse } from "next/server";
import { isAdminAuthenticated } from "@/lib/auth";
import { createProduct, getProducts } from "@/lib/db";

export async function GET(req: NextRequest) {
  const onlyActive = req.nextUrl.searchParams.get("all") !== "1";
  if (!onlyActive) {
    const authed = await isAdminAuthenticated();
    return NextResponse.json(getProducts(!authed));
  }
  return NextResponse.json(getProducts(true));
}

export async function POST(req: NextRequest) {
  if (!(await isAdminAuthenticated())) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }
  try {
    const body = await req.json();
    if (!body.modelName || body.price === undefined) {
      return NextResponse.json(
        { error: "Model name and price are required" },
        { status: 400 }
      );
    }
    const product = createProduct({
      modelName: String(body.modelName).trim(),
      category: body.category || "iphone",
      condition: body.condition || "used",
      description: String(body.description || ""),
      specsLine: String(body.specsLine || ""),
      storage: String(body.storage || ""),
      color: String(body.color || ""),
      batteryHealth: String(body.batteryHealth || ""),
      warrantyMonths: Number(body.warrantyMonths ?? 24),
      price: Number(body.price),
      branch: body.branch || "Kochi",
      minPriceFilter: body.minPriceFilter ? Number(body.minPriceFilter) : undefined,
      maxPriceFilter: body.maxPriceFilter ? Number(body.maxPriceFilter) : undefined,
      images: Array.isArray(body.images) ? body.images : [],
      active: body.active !== false,
    });
    return NextResponse.json(product, { status: 201 });
  } catch {
    return NextResponse.json({ error: "Failed to create product" }, { status: 400 });
  }
}
