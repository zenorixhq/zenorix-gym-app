import React from "react";
import { redirect } from "next/navigation";
import { AdminShell } from "@/components/AdminShell";
import { AdminHeroSlidesClient } from "@/components/AdminHeroSlidesClient";
import { isAdminAuthenticated } from "@/lib/auth";
import { getHeroSlides } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function AdminHeroSlidesPage() {
  if (!(await isAdminAuthenticated())) {
    redirect("/admin/login");
  }
  const slides = await getHeroSlides(false);

  return (
    <AdminShell>
      <AdminHeroSlidesClient initialSlides={slides} />
    </AdminShell>
  );
}
