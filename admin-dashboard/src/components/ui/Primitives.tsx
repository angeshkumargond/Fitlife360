"use client";

import React from "react";

export function Panel({
  title,
  subtitle,
  actions,
  children,
}: {
  title: string;
  subtitle?: string;
  actions?: React.ReactNode;
  children: React.ReactNode;
}) {
  return (
    <section className="rounded-2xl border border-white/10 bg-[#102A43] p-5 shadow-lg">
      <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="text-lg font-semibold text-white">{title}</h2>
          {subtitle && <p className="text-xs text-[#B8C7D9]">{subtitle}</p>}
        </div>
        {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
      </div>
      {children}
    </section>
  );
}

export function StatCard({
  label,
  value,
  hint,
  accent = "#16A58A",
}: {
  label: string;
  value: string | number;
  hint?: string;
  accent?: string;
}) {
  return (
    <div className="rounded-2xl border border-white/10 bg-[#102A43] p-4 shadow">
      <p className="text-xs font-medium text-[#B8C7D9]">{label}</p>
      <p className="mt-1 text-2xl font-bold" style={{ color: accent }}>
        {value}
      </p>
      {hint && <p className="mt-1 text-[11px] text-[#B8C7D9]">{hint}</p>}
    </div>
  );
}

export function Badge({
  children,
  tone = "teal",
}: {
  children: React.ReactNode;
  tone?: "teal" | "blue" | "gold" | "red" | "muted";
}) {
  const styles: Record<string, string> = {
    teal: "bg-[#16A58A]/20 text-[#16A58A] border-[#16A58A]/30",
    blue: "bg-[#0878E8]/20 text-[#68B5FF] border-[#0878E8]/30",
    gold: "bg-[#FFD600]/15 text-[#FFD600] border-[#FFD600]/30",
    red: "bg-red-500/20 text-red-300 border-red-400/30",
    muted: "bg-white/10 text-[#B8C7D9] border-white/15",
  };
  return (
    <span
      className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-[11px] font-medium ${styles[tone]}`}
    >
      {children}
    </span>
  );
}

export const inputCls =
  "w-full rounded-lg border border-white/15 bg-[#071B36] px-3 py-2 text-sm text-white placeholder:text-[#B8C7D9]/50 outline-none focus:border-[#16A58A]";

export const primaryBtnCls =
  "inline-flex items-center gap-1.5 rounded-lg bg-[#16A58A] px-3.5 py-2 text-xs font-semibold text-white transition hover:bg-[#138e77] disabled:opacity-50";

export const secondaryBtnCls =
  "inline-flex items-center gap-1.5 rounded-lg border border-white/15 bg-[#071B36] px-3 py-1.5 text-xs font-medium text-[#B8C7D9] transition hover:border-white/30 hover:text-white";
