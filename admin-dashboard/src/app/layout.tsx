import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "FITLIFE 360 — Admin Command Center",
  description: "Content, Exercise, 3D Animation, Nutrition, AI Coach & Subscription Management for FITLIFE 360.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className="min-h-screen bg-[#071B36] text-white antialiased">{children}</body>
    </html>
  );
}
