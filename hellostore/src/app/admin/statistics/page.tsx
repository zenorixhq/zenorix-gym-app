import React from "react";
import { redirect } from "next/navigation";
import { AdminShell } from "@/components/AdminShell";
import { AdminStatsClient } from "@/components/AdminStatsClient";
import { isAdminAuthenticated } from "@/lib/auth";
import { getStatistics } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function AdminStatisticsPage() {
  if (!(await isAdminAuthenticated())) {
    redirect("/admin/login");
  }
  const stats = await getStatistics();

  return (
    <AdminShell>
      <AdminStatsClient initialStats={stats} />
    </AdminShell>
  );
}
