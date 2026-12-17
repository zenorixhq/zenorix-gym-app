import React from "react";
import { redirect } from "next/navigation";
import { AdminShell } from "@/components/AdminShell";
import { AdminSettingsClient } from "@/components/AdminSettingsClient";
import { isAdminAuthenticated } from "@/lib/auth";
import { getSiteSettings } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function AdminSettingsPage() {
  if (!(await isAdminAuthenticated())) {
    redirect("/admin/login");
  }
  const settings = await getSiteSettings();

  return (
    <AdminShell>
      <AdminSettingsClient initialSettings={settings} />
    </AdminShell>
  );
}
