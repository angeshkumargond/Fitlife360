"use client";

import React, { useEffect, useState } from "react";
import { Send, Trash2 } from "lucide-react";
import {
  Badge,
  inputCls,
  Panel,
  primaryBtnCls,
  secondaryBtnCls,
} from "@/components/ui/Primitives";
import type {
  AiSettingsRecord,
  CmsContentRecord,
  NotificationRecord,
} from "@/lib/data/types";

export function AiCoachConfigModule({ canWrite }: { canWrite: boolean }) {
  const [cfg, setCfg] = useState<AiSettingsRecord | null>(null);
  const [saved, setSaved] = useState<string | null>(null);

  useEffect(() => {
    fetch("/api/ai-settings")
      .then((r) => r.json())
      .then((d) => setCfg(d.aiSettings));
  }, []);

  async function save(e: React.FormEvent) {
    e.preventDefault();
    if (!cfg) return;
    setSaved(null);
    const res = await fetch("/api/ai-settings", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(cfg),
    });
    if (res.ok) setSaved("AI Coach settings updated.");
  }

  if (!cfg) return <p className="text-xs text-[#B8C7D9]">Loading AI settings...</p>;

  return (
    <Panel
      title="AI Personal Fitness Coach Configuration"
      subtitle="Control model, safety instructions, and tier daily limits. API keys remain strictly server-side."
      actions={
        <Badge tone={cfg.apiKeyConfigured ? "teal" : "gold"}>
          {cfg.apiKeyConfigured
            ? "LLM_API_KEY Configured (Server)"
            : "LLM_API_KEY Not Set (Safe Fallback Active)"}
        </Badge>
      }
    >
      {saved && (
        <p className="mb-3 rounded-lg bg-[#16A58A]/20 px-3 py-2 text-xs text-[#16A58A]">
          {saved}
        </p>
      )}
      <form onSubmit={save} className="space-y-4 text-xs">
        <div className="grid grid-cols-1 gap-3 md:grid-cols-4">
          <div>
            <label className="mb-1 block text-[#B8C7D9]">AI Provider</label>
            <input
              className={inputCls}
              disabled={!canWrite}
              value={cfg.provider}
              onChange={(e) => setCfg({ ...cfg, provider: e.target.value })}
            />
          </div>
          <div>
            <label className="mb-1 block text-[#B8C7D9]">Model Name</label>
            <input
              className={inputCls}
              disabled={!canWrite}
              value={cfg.modelName}
              onChange={(e) => setCfg({ ...cfg, modelName: e.target.value })}
            />
          </div>
          <div>
            <label className="mb-1 block text-[#B8C7D9]">Free Daily Msg Limit</label>
            <input
              className={inputCls}
              type="number"
              disabled={!canWrite}
              value={cfg.dailyFreeLimit}
              onChange={(e) => setCfg({ ...cfg, dailyFreeLimit: Number(e.target.value) })}
            />
          </div>
          <div>
            <label className="mb-1 block text-[#B8C7D9]">Premium Daily Msg Limit</label>
            <input
              className={inputCls}
              type="number"
              disabled={!canWrite}
              value={cfg.dailyPremiumLimit}
              onChange={(e) => setCfg({ ...cfg, dailyPremiumLimit: Number(e.target.value) })}
            />
          </div>
        </div>
        <div>
          <label className="mb-1 block text-[#B8C7D9]">System Instructions</label>
          <textarea
            className={inputCls}
            rows={3}
            disabled={!canWrite}
            value={cfg.systemInstructions}
            onChange={(e) => setCfg({ ...cfg, systemInstructions: e.target.value })}
          />
        </div>
        <div>
          <label className="mb-1 block text-[#B8C7D9]">Medical & Diet Safety Instructions</label>
          <textarea
            className={inputCls}
            rows={3}
            disabled={!canWrite}
            value={cfg.safetyInstructions}
            onChange={(e) => setCfg({ ...cfg, safetyInstructions: e.target.value })}
          />
        </div>
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex gap-4">
            <label className="flex items-center gap-2 text-[#B8C7D9]">
              <input
                type="checkbox"
                disabled={!canWrite}
                checked={cfg.isCoachEnabled}
                onChange={(e) => setCfg({ ...cfg, isCoachEnabled: e.target.checked })}
              />
              Enable AI Coach
            </label>
            <label className="flex items-center gap-2 text-[#B8C7D9]">
              <input
                type="checkbox"
                disabled={!canWrite}
                checked={cfg.isFoodPhotoEnabled}
                onChange={(e) => setCfg({ ...cfg, isFoodPhotoEnabled: e.target.checked })}
              />
              Enable AI Food Photo Estimator
            </label>
          </div>
          {canWrite && (
            <button type="submit" className={primaryBtnCls}>
              Save AI Configuration
            </button>
          )}
        </div>
      </form>
    </Panel>
  );
}

export function CmsModule({ canWrite }: { canWrite: boolean }) {
  const [pages, setPages] = useState<CmsContentRecord[]>([]);
  const [form, setForm] = useState({
    contentType: "tip" as CmsContentRecord["contentType"],
    title: "",
    titleHi: "",
    body: "",
  });

  async function load() {
    const res = await fetch("/api/cms");
    const data = await res.json();
    if (res.ok) setPages(data.cmsPages);
  }

  useEffect(() => {
    load();
  }, []);

  async function create(e: React.FormEvent) {
    e.preventDefault();
    const res = await fetch("/api/cms", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ ...form, isPublished: true }),
    });
    if (res.ok) {
      setForm({ ...form, title: "", titleHi: "", body: "" });
      await load();
    }
  }

  async function remove(id: string) {
    await fetch(`/api/cms?id=${encodeURIComponent(id)}`, { method: "DELETE" });
    await load();
  }

  return (
    <Panel
      title="Content Management System (CMS)"
      subtitle="Manage banners, daily fitness tips, quotes, articles, FAQs, and announcements"
    >
      {canWrite && (
        <form
          onSubmit={create}
          className="mb-5 grid grid-cols-1 gap-3 rounded-xl border border-white/10 bg-[#071B36] p-4 md:grid-cols-3"
        >
          <select
            className={inputCls}
            value={form.contentType}
            onChange={(e) =>
              setForm({
                ...form,
                contentType: e.target.value as CmsContentRecord["contentType"],
              })
            }
          >
            <option value="banner">Homepage Banner</option>
            <option value="tip">Fitness Tip</option>
            <option value="quote">Motivational Quote</option>
            <option value="article">Educational Article</option>
            <option value="faq">FAQ</option>
            <option value="announcement">Announcement</option>
          </select>
          <input
            className={inputCls}
            placeholder="Title (English)"
            required
            value={form.title}
            onChange={(e) => setForm({ ...form, title: e.target.value })}
          />
          <input
            className={inputCls}
            placeholder="Title (Hindi)"
            value={form.titleHi}
            onChange={(e) => setForm({ ...form, titleHi: e.target.value })}
          />
          <textarea
            className={`${inputCls} md:col-span-3`}
            rows={2}
            placeholder="Content body..."
            required
            value={form.body}
            onChange={(e) => setForm({ ...form, body: e.target.value })}
          />
          <div className="flex justify-end md:col-span-3">
            <button type="submit" className={primaryBtnCls}>
              Publish Content
            </button>
          </div>
        </form>
      )}

      <div className="space-y-2.5">
        {pages.map((p) => (
          <div
            key={p.id}
            className="flex items-start justify-between gap-3 rounded-xl border border-white/10 bg-[#071B36] p-3.5 text-xs"
          >
            <div>
              <div className="flex items-center gap-2">
                <Badge tone="blue">{p.contentType}</Badge>
                <span className="font-semibold text-white">{p.title}</span>
              </div>
              <p className="mt-1 text-[#B8C7D9]">{p.body}</p>
            </div>
            {canWrite && (
              <button
                className="rounded-lg border border-red-400/30 p-1.5 text-red-300 hover:bg-red-500/15"
                onClick={() => remove(p.id)}
              >
                <Trash2 className="h-3.5 w-3.5" />
              </button>
            )}
          </div>
        ))}
      </div>
    </Panel>
  );
}

export function NotificationsModule({ canWrite }: { canWrite: boolean }) {
  const [items, setItems] = useState<NotificationRecord[]>([]);
  const [form, setForm] = useState({
    title: "",
    body: "",
    targetAudience: "all" as NotificationRecord["targetAudience"],
    status: "sent" as NotificationRecord["status"],
  });

  async function load() {
    const res = await fetch("/api/notifications");
    const data = await res.json();
    if (res.ok) setItems(data.notifications);
  }

  useEffect(() => {
    load();
  }, []);

  async function send(e: React.FormEvent) {
    e.preventDefault();
    const res = await fetch("/api/notifications", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ ...form, scheduledFor: null }),
    });
    if (res.ok) {
      setForm({ ...form, title: "", body: "" });
      await load();
    }
  }

  return (
    <Panel
      title="Push Notifications & Reminders"
      subtitle="Target user segments with encouraging reminders (never guilt-based)"
    >
      {canWrite && (
        <form
          onSubmit={send}
          className="mb-5 grid grid-cols-1 gap-3 rounded-xl border border-white/10 bg-[#071B36] p-4 md:grid-cols-3"
        >
          <input
            className={inputCls}
            placeholder="Notification Title"
            required
            value={form.title}
            onChange={(e) => setForm({ ...form, title: e.target.value })}
          />
          <select
            className={inputCls}
            value={form.targetAudience}
            onChange={(e) =>
              setForm({
                ...form,
                targetAudience: e.target.value as NotificationRecord["targetAudience"],
              })
            }
          >
            <option value="all">All Users</option>
            <option value="beginners">Beginners</option>
            <option value="free">Free Plan Users</option>
            <option value="premium">Premium Members</option>
            <option value="inactive">Gentle Check-In (Inactive)</option>
          </select>
          <select
            className={inputCls}
            value={form.status}
            onChange={(e) =>
              setForm({
                ...form,
                status: e.target.value as NotificationRecord["status"],
              })
            }
          >
            <option value="sent">Queue Immediate Dispatch</option>
            <option value="scheduled">Save as Scheduled</option>
            <option value="draft">Save Draft</option>
          </select>
          <input
            className={`${inputCls} md:col-span-2`}
            placeholder="Encouraging message body..."
            required
            value={form.body}
            onChange={(e) => setForm({ ...form, body: e.target.value })}
          />
          <div className="flex justify-end">
            <button type="submit" className={primaryBtnCls}>
              <Send className="h-3.5 w-3.5" />
              Dispatch
            </button>
          </div>
        </form>
      )}

      <div className="space-y-2">
        {items.map((n) => (
          <div
            key={n.id}
            className="flex items-center justify-between gap-2 rounded-xl border border-white/10 bg-[#071B36] p-3 text-xs"
          >
            <div>
              <p className="font-semibold text-white">{n.title}</p>
              <p className="text-[#B8C7D9]">{n.body}</p>
            </div>
            <div className="flex items-center gap-2">
              <Badge tone="blue">{n.targetAudience}</Badge>
              <Badge tone="teal">{n.status}</Badge>
            </div>
          </div>
        ))}
      </div>
    </Panel>
  );
}
