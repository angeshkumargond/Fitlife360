"use client";

import React, { useEffect, useState } from "react";
import { Panel, StatCard, Badge } from "@/components/ui/Primitives";
import type { AuditLogRecord } from "@/lib/data/types";

interface OverviewData {
  dataMode: string;
  kpis: {
    totalUsers: number;
    activeUsers: number;
    newRegistrations30d: number;
    dauEstimate: number;
    mauEstimate: number;
    totalWorkoutsCompleted: number;
    publishedExercises: number;
    verifiedAnimations: number;
    totalAnimations: number;
    publishedPrograms: number;
    indianFoodsCount: number;
    premiumUsers: number;
    estimatedMrrInr: number;
    retentionRatePct: number;
  };
  popularExercises: Array<{
    id: string;
    name: string;
    environment: string;
    demoSessionsCount: number;
  }>;
  recentAuditLogs: AuditLogRecord[];
}

export function OverviewModule() {
  const [data, setData] = useState<OverviewData | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    fetch("/api/overview")
      .then((r) => r.json())
      .then((d) => {
        if (d.error) setError(d.error);
        else setData(d);
      })
      .catch(() => setError("Failed to load overview metrics"));
  }, []);

  if (error) return <p className="text-sm text-red-300">{error}</p>;
  if (!data) return <p className="text-sm text-[#B8C7D9]">Loading dashboard metrics...</p>;

  const { kpis } = data;

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h1 className="text-xl font-bold text-white">Platform Overview & Analytics</h1>
          <p className="text-xs text-[#B8C7D9]">
            Data source:{" "}
            <span className="font-semibold text-[#16A58A]">
              {data.dataMode === "supabase"
                ? "Supabase PostgreSQL"
                : "Local Persistent Dev Store (Demo Seeded)"}
            </span>
          </p>
        </div>
        <Badge tone="gold">Retention: {kpis.retentionRatePct}%</Badge>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard label="Total Registered Users" value={kpis.totalUsers} hint={`${kpis.activeUsers} active accounts`} />
        <StatCard label="DAU / MAU (Est.)" value={`${kpis.dauEstimate} / ${kpis.mauEstimate}`} accent="#0878E8" hint="Based on active demo records" />
        <StatCard label="Completed Workouts" value={kpis.totalWorkoutsCompleted} accent="#16A58A" hint={`${kpis.publishedPrograms} active programs`} />
        <StatCard label="Est. Monthly Revenue" value={`₹${kpis.estimatedMrrInr}`} accent="#FFD600" hint={`${kpis.premiumUsers} Premium subscribers`} />
        <StatCard label="Published Exercises" value={kpis.publishedExercises} />
        <StatCard label="Verified 3D / Video Assets" value={`${kpis.verifiedAnimations} / ${kpis.totalAnimations}`} accent="#0878E8" hint="Biomechanics verification enforced" />
        <StatCard label="Indian Food Entries" value={kpis.indianFoodsCount} hint="Verified nutrition reference values" />
        <StatCard label="New Registrations (30d)" value={kpis.newRegistrations30d} accent="#FFD600" />
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <Panel title="Popular Exercises (Demo Engagement)" subtitle="Relative activity across Home & Gym catalogs">
          <div className="space-y-3">
            {data.popularExercises.map((ex) => (
              <div key={ex.id} className="space-y-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-medium text-white">{ex.name}</span>
                  <span className="text-[#B8C7D9]">
                    {ex.environment.toUpperCase()} • {ex.demoSessionsCount} sessions
                  </span>
                </div>
                <div className="h-2 w-full overflow-hidden rounded-full bg-[#071B36]">
                  <div
                    className="h-full rounded-full bg-[#16A58A]"
                    style={{ width: `${Math.min(100, (ex.demoSessionsCount / 130) * 100)}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </Panel>

        <Panel title="Recent Admin Activity Audit Log" subtitle="Immutable administrative action trail">
          <div className="space-y-2.5">
            {data.recentAuditLogs.map((log) => (
              <div
                key={log.id}
                className="flex items-start justify-between gap-2 rounded-xl border border-white/10 bg-[#071B36] p-3 text-xs"
              >
                <div>
                  <p className="font-semibold text-white">{log.action}</p>
                  <p className="text-[#B8C7D9]">{log.details}</p>
                  <p className="mt-0.5 text-[11px] text-[#B8C7D9]/70">{log.adminEmail}</p>
                </div>
                <span className="shrink-0 text-[11px] text-[#B8C7D9]">
                  {new Date(log.createdAt).toLocaleTimeString()}
                </span>
              </div>
            ))}
          </div>
        </Panel>
      </div>
    </div>
  );
}
