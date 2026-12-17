import type { Metadata } from "next";
import { DM_Sans, Inter } from "next/font/google";
import MascotAssistant from "@/components/MascotAssistant";
import "./globals.css";

const dmSans = DM_Sans({
  variable: "--font-dm-sans",
  subsets: ["latin"],
  weight: ["400", "500", "600", "700"],
});

const inter = Inter({
  variable: "--font-inter",
  subsets: ["latin"],
  weight: ["400", "500", "600", "700"],
});

export const metadata: Metadata = {
  title: "Hello Store | Premium Apple Devices Across Kerala",
  description:
    "iPhones, MacBooks and iPads. New and pre-owned. Every device comes with warranty. Five stores across Kerala.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${dmSans.variable} ${inter.variable} h-full antialiased`}
    >
      <body className="min-h-full flex flex-col bg-[#f7f5f1] text-[#1a1a1a]">
        {children}
        {process.env.NEXT_PUBLIC_ENABLE_MASCOT !== "false" && (
          <MascotAssistant />
        )}
      </body>
    </html>
  );
}
