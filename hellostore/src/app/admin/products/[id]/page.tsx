import React from "react";
import { notFound, redirect } from "next/navigation";
import { AdminShell } from "@/components/AdminShell";
import { ProductForm } from "@/components/ProductForm";
import { isAdminAuthenticated } from "@/lib/auth";
import { getProductById } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function EditProductPage(props: {
  params: Promise<{ id: string }>;
}) {
  if (!(await isAdminAuthenticated())) {
    redirect("/admin/login");
  }
  const { id } = await props.params;
  const product = await getProductById(id);
  if (!product) {
    notFound();
  }

  return (
    <AdminShell>
      <ProductForm initial={product} />
    </AdminShell>
  );
}
