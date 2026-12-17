import React from "react";
import { redirect } from "next/navigation";
import { AdminShell } from "@/components/AdminShell";
import { AdminReviewsClient } from "@/components/AdminReviewsClient";
import { isAdminAuthenticated } from "@/lib/auth";
import { getReviews } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function AdminReviewsPage() {
  if (!(await isAdminAuthenticated())) {
    redirect("/admin/login");
  }
  const reviews = await getReviews(false);

  return (
    <AdminShell>
      <AdminReviewsClient initialReviews={reviews} />
    </AdminShell>
  );
}
