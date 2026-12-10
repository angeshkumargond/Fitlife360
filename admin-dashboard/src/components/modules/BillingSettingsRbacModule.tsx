"use client";

import React, { useEffect, useState } from "react";
import {
  Badge,
  inputCls,
  Panel,
  primaryBtnCls,
  secondaryBtnCls,
} from "@/components/ui/Primitives";
import type {
  AdminRoleSlug,
  AuditLogRecord,
  CouponRecord,
  GeneralSettingsRecord,
  SubscriptionPlanRecord,
} from "@/lib/data/types";

export function SubscriptionsModule({ canWrite }: { canWrite: boolean }) {
  const [plans, setPlans] = useState<SubscriptionPlanRecord[]>([]);
  const [coupons, setCoupons] = useState<CouponRecord[]>([]);
  const [couponCode, setCouponCode] = useState("");
  const [discount, setDiscount] = useState(15);

  async function load() {
    const res = await fetch("/api/subscriptions");
    const data = await res.json();
    if (res.ok) {
      setPlans(data.plans);
      setCoupons(data.coupons);
    }
  }

  useEffect(() => {
    load();
  }, []);

  async function updatePrice(plan: SubscriptionPlanRecord, nextPrice: number) {
    await fetch("/api/subscriptions", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ type: "plan", id: plan.id, priceAmount: nextPrice }),
    });
    await load();
  }

  async function addCoupon(e: React.FormEvent) {
    e.preventDefault();
    const res = await fetch("/api/subscriptions", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        type: "coupon",
        code: couponCode,
        discountPercent: discount,
        maxRedemptions: 200,
      }),
    });
    if (res.ok) {
      setCouponCode("");
      await load();
    }
  }

  return (
    <div className="space-y-4">
      <Panel
        title="Subscription Plans & Dynamic Pricing"
        subtitle="Manage Free & Premium tiers, pricing, and Play/App Store feature control"
      >
        <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
          {plans.map((p) => (
            <div
              key={p.id}
              className="rounded-xl border border-white/10 bg-[#071B36] p-4 text-xs"
            >
              <div className="flex items-center justify-between">
                <h3 className="text-sm font-semibold text-white">{p.name}</h3>
                <Badge tone={p.billingPeriod === "free" ? "muted" : "gold"}>
                  {p.billingPeriod}
                </Badge>
              </div>
              <p className="mt-2 text-2xl font-bold text-[#16A58A]">
                {p.currency} {p.priceAmount}
              </p>
              <ul className="mt-3 space-y-1 text-[#B8C7D9]">
                {p.features.map((f) => (
                  <li key={f}>• {f}</li>
                ))}
              </ul>
              {canWrite && p.billingPeriod !== "free" && (
                <div className="mt-4 flex gap-2">
                  <button
                    className={secondaryBtnCls}
                    onClick={() => updatePrice(p, p.priceAmount + 50)}
                  >
                    +50 {p.currency}
                  </button>
                  <button
                    className={secondaryBtnCls}
                    onClick={() => updatePrice(p, Math.max(49, p.priceAmount - 50))}
                  >
                    -50 {p.currency}
                  </button>
                </div>
              )}
            </div>
          ))}
        </div>
      </Panel>

      <Panel title="Promotional Coupons">
        {canWrite && (
          <form onSubmit={addCoupon} className="mb-4 flex flex-wrap gap-2">
            <input
              className={`${inputCls} max-w-xs`}
              placeholder="Coupon Code (e.g. DIWALI25)"
              required
              value={couponCode}
              onChange={(e) => setCouponCode(e.target.value.toUpperCase())}
            />
            <input
              className={`${inputCls} w-32`}
              type="number"
              min={1}
              max={90}
              value={discount}
              onChange={(e) => setDiscount(Number(e.target.value))}
            />
            <button type="submit" className={primaryBtnCls}>
              Create Coupon
            </button>
          </form>
        )}
        <div className="flex flex-wrap gap-2">
          {coupons.map((c) => (
            <div
              key={c.id}
              className="rounded-xl border border-white/10 bg-[#071B36] px-3.5 py-2 text-xs"
            >
              <span className="font-bold text-[#FFD600]">{c.code}</span>{" "}
              <span className="text-[#B8C7D9]">
                — {c.discountPercent}% off ({c.redeemedCount}/{c.maxRedemptions} used)
              </span>
            </div>
          ))}
        </div>
      </Panel>
    </div>
  );
}

export function GeneralSettingsModule({ canWrite }: { canWrite: boolean }) {
  const [settings, setSettings] = useState<GeneralSettingsRecord | null>(null);
  const [saved, setSaved] = useState<string | null>(null);

  useEffect(() => {
    fetch("/api/settings")
      .then((r) => r.json())
      .then((d) => setSettings(d.generalSettings));
  }, []);

  async function save(e: React.FormEvent) {
    e.preventDefault();
    if (!settings) return;
    const res = await fetch("/api/settings", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(settings),
    });
    if (res.ok) setSaved("General settings saved.");
  }

  if (!settings) return <p className="text-xs text-[#B8C7D9]">Loading settings...</p>;

  return (
    <Panel title="General App Settings" subtitle="Branding, languages, legal policies, and maintenance mode">
      {saved && (
        <p className="mb-3 rounded-lg bg-[#16A58A]/20 px-3 py-2 text-xs text-[#16A58A]">
          {saved}
        </p>
      )}
      <form onSubmit={save} className="space-y-4 text-xs">
        <div className="grid grid-cols-1 gap-3 md:grid-cols-3">
          <input
            className={inputCls}
            disabled={!canWrite}
            value={settings.appName}
            onChange={(e) => setSettings({ ...settings, appName: e.target.value })}
            placeholder="App Name"
          />
          <input
            className={inputCls}
            disabled={!canWrite}
            value={settings.contactEmail}
            onChange={(e) => setSettings({ ...settings, contactEmail: e.target.value })}
            placeholder="Support Email"
          />
          <input
            className={inputCls}
            disabled={!canWrite}
            value={settings.timeZone}
            onChange={(e) => setSettings({ ...settings, timeZone: e.target.value })}
            placeholder="Time Zone"
          />
        </div>
        <input
          className={inputCls}
          disabled={!canWrite}
          value={settings.tagline}
          onChange={(e) => setSettings({ ...settings, tagline: e.target.value })}
          placeholder="Tagline"
        />
        <textarea
          className={inputCls}
          rows={2}
          disabled={!canWrite}
          value={settings.privacyPolicy}
          onChange={(e) => setSettings({ ...settings, privacyPolicy: e.target.value })}
        />
        <div className="flex flex-wrap items-center justify-between gap-3">
          <label className="flex items-center gap-2 text-[#B8C7D9]">
            <input
              type="checkbox"
              disabled={!canWrite}
              checked={settings.maintenanceMode}
              onChange={(e) =>
                setSettings({ ...settings, maintenanceMode: e.target.checked })
              }
            />
            Enable Maintenance Mode
          </label>
          {canWrite && (
            <button type="submit" className={primaryBtnCls}>
              Save General Settings
            </button>
          )}
        </div>
      </form>
    </Panel>
  );
}

export function RbacAuditModule() {
  const [data, setData] = useState<{
    adminUsers: Array<{ id: string; email: string; fullName: string; role: AdminRoleSlug; isActive: boolean }>;
    roles: Array<{ slug: string; name: string; permissions: string[] }>;
    auditLogs: AuditLogRecord[];
  } | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [form, setForm] = useState({
    email: "",
    fullName: "",
    password: "",
    role: "content_manager" as AdminRoleSlug,
  });

  async function load() {
    const res = await fetch("/api/admin-roles");
    const json = await res.json();
    if (!res.ok) {
      setError(json.error || "Super Admin access required");
      return;
    }
    setData(json);
  }

  useEffect(() => {
    load();
  }, []);

  async function createAdmin(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    const res = await fetch("/api/admin-roles", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(form),
    });
    const json = await res.json();
    if (!res.ok) {
      setError(json.error);
      return;
    }
    setForm({ email: "", fullName: "", password: "", role: "content_manager" });
    await load();
  }

  if (error && !data) {
    return (
      <Panel title="Admin Roles & Audit Logs">
        <p className="text-xs text-red-300">{error}</p>
      </Panel>
    );
  }

  if (!data) return <p className="text-xs text-[#B8C7D9]">Loading RBAC matrix...</p>;

  return (
    <div className="space-y-4">
      <Panel title="Admin Users & Role-Based Access Control (RBAC)">
        {error && <p className="mb-3 text-xs text-red-300">{error}</p>}
        <form
          onSubmit={createAdmin}
          className="mb-4 grid grid-cols-1 gap-3 rounded-xl border border-white/10 bg-[#071B36] p-4 md:grid-cols-4"
        >
          <input
            className={inputCls}
            placeholder="Full Name"
            required
            value={form.fullName}
            onChange={(e) => setForm({ ...form, fullName: e.target.value })}
          />
          <input
            className={inputCls}
            type="email"
            placeholder="Admin Email"
            required
            value={form.email}
            onChange={(e) => setForm({ ...form, email: e.target.value })}
          />
          <input
            className={inputCls}
            type="password"
            placeholder="Min 8-char Password"
            required
            value={form.password}
            onChange={(e) => setForm({ ...form, password: e.target.value })}
          />
          <div className="flex gap-2">
            <select
              className={inputCls}
              value={form.role}
              onChange={(e) => setForm({ ...form, role: e.target.value as AdminRoleSlug })}
            >
              {data.roles.map((r) => (
                <option key={r.slug} value={r.slug}>
                  {r.name}
                </option>
              ))}
            </select>
            <button type="submit" className={primaryBtnCls}>
              Add
            </button>
          </div>
        </form>

        <div className="grid grid-cols-1 gap-3 md:grid-cols-3">
          {data.adminUsers.map((u) => (
            <div
              key={u.id}
              className="rounded-xl border border-white/10 bg-[#071B36] p-3 text-xs"
            >
              <p className="font-semibold text-white">{u.fullName}</p>
              <p className="text-[#B8C7D9]">{u.email}</p>
              <div className="mt-2">
                <Badge tone="gold">{u.role}</Badge>
              </div>
            </div>
          ))}
        </div>
      </Panel>

      <Panel title="Administrative Audit Trail">
        <div className="max-h-72 space-y-2 overflow-y-auto text-xs">
          {data.auditLogs.map((a) => (
            <div
              key={a.id}
              className="flex justify-between gap-2 rounded-lg bg-[#071B36] p-2.5"
            >
              <div>
                <span className="font-semibold text-[#16A58A]">{a.action}</span>{" "}
                <span className="text-white">({a.entityType})</span> — {a.details}
                <p className="text-[11px] text-[#B8C7D9]">{a.adminEmail}</p>
              </div>
              <span className="shrink-0 text-[11px] text-[#B8C7D9]">
                {new Date(a.createdAt).toLocaleString()}
              </span>
            </div>
          ))}
        </div>
      </Panel>
    </div>
  );
}
