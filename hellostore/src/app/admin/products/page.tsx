import React from "react";
import { redirect } from "next/navigation";
import { AdminShell } from "@/components/AdminShell";
import { AdminProductsClient } from "@/components/AdminProductsClient";
import { isAdminAuthenticated } from "@/lib/auth";
import { getProducts } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function AdminProductsPage() {
  if (!(await isAdminAuthenticated())) {
    redirect("/admin/login");
  }
  const products = await getProducts(false);

  return (
    <AdminShell>
      <AdminProductsClient initialProducts={products} />
    </AdminShell>
  );
}
