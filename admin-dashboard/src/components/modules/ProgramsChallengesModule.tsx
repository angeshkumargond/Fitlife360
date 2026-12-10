"use client";

import React, { useEffect, useState } from "react";
import { Plus, Trash2 } from "lucide-react";
import {
  Badge,
  inputCls,
  Panel,
  primaryBtnCls,
  secondaryBtnCls,
} from "@/components/ui/Primitives";
import type { ChallengeRecord, WorkoutProgramRecord } from "@/lib/data/types";

export function ProgramsModule({ canWrite }: { canWrite: boolean }) {
  const [programs, setPrograms] = useState<WorkoutProgramRecord[]>([]);
  const [showForm, setShowForm] = useState(false);
  const [form, setForm] = useState({
    title: "",
    titleHi: "",
    description: "",
    goal: "General Fitness",
    environment: "home" as "home" | "gym" | "both",
    difficulty: "beginner" as "beginner" | "intermediate" | "advanced",
    durationDays: 30,
    daysPerWeek: 4,
    sessionMinutes: 25,
    isPremium: false,
  });

  async function load() {
    const res = await fetch("/api/programs");
    const data = await res.json();
    if (res.ok) setPrograms(data.programs);
  }

  useEffect(() => {
    load();
  }, []);

  async function createProgram(e: React.FormEvent) {
    e.preventDefault();
    const res = await fetch("/api/programs", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        ...form,
        isPublished: true,
        days: [{ dayNumber: 1, title: "Day 1 Starter", isRestDay: false, exerciseIds: [] }],
      }),
    });
    if (res.ok) {
      setShowForm(false);
      setForm({ ...form, title: "", titleHi: "", description: "" });
      await load();
    }
  }

  async function togglePublish(p: WorkoutProgramRecord) {
    await fetch("/api/programs", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: p.id, isPublished: !p.isPublished }),
    });
    await load();
  }

  async function remove(id: string) {
    await fetch(`/api/programs?id=${encodeURIComponent(id)}`, { method: "DELETE" });
    await load();
  }

  return (
    <Panel
      title="Workout Programs Management"
      subtitle="Build and publish 7/14/30/60/90-day editable Home & Gym training programs"
      actions={
        canWrite && (
          <button className={primaryBtnCls} onClick={() => setShowForm((v) => !v)}>
            <Plus className="h-4 w-4" />
            {showForm ? "Close" : "Create Program"}
          </button>
        )
      }
    >
      {showForm && canWrite && (
        <form
          onSubmit={createProgram}
          className="mb-5 grid grid-cols-1 gap-3 rounded-xl border border-[#16A58A]/30 bg-[#071B36] p-4 md:grid-cols-3"
        >
          <input
            className={inputCls}
            placeholder="Program Title"
            required
            value={form.title}
            onChange={(e) => setForm({ ...form, title: e.target.value })}
          />
          <input
            className={inputCls}
            placeholder="Hindi Title"
            value={form.titleHi}
            onChange={(e) => setForm({ ...form, titleHi: e.target.value })}
          />
          <input
            className={inputCls}
            placeholder="Goal (e.g. Muscle Building)"
            required
            value={form.goal}
            onChange={(e) => setForm({ ...form, goal: e.target.value })}
          />
          <select
            className={inputCls}
            value={form.environment}
            onChange={(e) =>
              setForm({ ...form, environment: e.target.value as "home" | "gym" | "both" })
            }
          >
            <option value="home">Home</option>
            <option value="gym">Gym</option>
            <option value="both">Home & Gym</option>
          </select>
          <select
            className={inputCls}
            value={form.difficulty}
            onChange={(e) =>
              setForm({
                ...form,
                difficulty: e.target.value as "beginner" | "intermediate" | "advanced",
              })
            }
          >
            <option value="beginner">Beginner</option>
            <option value="intermediate">Intermediate</option>
            <option value="advanced">Advanced</option>
          </select>
          <input
            className={inputCls}
            type="number"
            placeholder="Duration Days"
            value={form.durationDays}
            onChange={(e) => setForm({ ...form, durationDays: Number(e.target.value) })}
          />
          <input
            className={`${inputCls} md:col-span-2`}
            placeholder="Program Description"
            required
            value={form.description}
            onChange={(e) => setForm({ ...form, description: e.target.value })}
          />
          <div className="flex items-center justify-between">
            <label className="flex items-center gap-2 text-xs text-[#B8C7D9]">
              <input
                type="checkbox"
                checked={form.isPremium}
                onChange={(e) => setForm({ ...form, isPremium: e.target.checked })}
              />
              Premium
            </label>
            <button type="submit" className={primaryBtnCls}>
              Save Program
            </button>
          </div>
        </form>
      )}

      <div className="space-y-3">
        {programs.map((p) => (
          <div
            key={p.id}
            className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-white/10 bg-[#071B36] p-4 text-xs"
          >
            <div>
              <div className="flex items-center gap-2">
                <h3 className="text-sm font-semibold text-white">{p.title}</h3>
                <Badge tone={p.environment === "gym" ? "blue" : "teal"}>
                  {p.environment}
                </Badge>
                {p.isPremium && <Badge tone="gold">PRO</Badge>}
                <Badge tone={p.isPublished ? "teal" : "muted"}>
                  {p.isPublished ? "Published" : "Draft"}
                </Badge>
              </div>
              <p className="mt-1 text-[#B8C7D9]">
                {p.durationDays} days • {p.daysPerWeek}x/week • ~{p.sessionMinutes} min •{" "}
                {p.difficulty}
              </p>
              <p className="mt-1 text-white/80">{p.description}</p>
            </div>
            {canWrite && (
              <div className="flex items-center gap-2">
                <button className={secondaryBtnCls} onClick={() => togglePublish(p)}>
                  {p.isPublished ? "Unpublish" : "Publish"}
                </button>
                <button
                  className="rounded-lg border border-red-400/30 p-1.5 text-red-300 hover:bg-red-500/15"
                  onClick={() => remove(p.id)}
                >
                  <Trash2 className="h-3.5 w-3.5" />
                </button>
              </div>
            )}
          </div>
        ))}
      </div>
    </Panel>
  );
}

export function ChallengesModule({ canWrite }: { canWrite: boolean }) {
  const [challenges, setChallenges] = useState<ChallengeRecord[]>([]);
  const [form, setForm] = useState({
    title: "",
    titleHi: "",
    description: "",
    durationDays: 30 as 7 | 14 | 30 | 60 | 90,
    category: "Habit",
    badgeName: "",
    taskSummary: "",
    completionRule: "",
    isPremium: false,
  });

  async function load() {
    const res = await fetch("/api/challenges");
    const data = await res.json();
    if (res.ok) setChallenges(data.challenges);
  }

  useEffect(() => {
    load();
  }, []);

  async function create(e: React.FormEvent) {
    e.preventDefault();
    const res = await fetch("/api/challenges", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ ...form, isPublished: true }),
    });
    if (res.ok) {
      setForm({ ...form, title: "", description: "", badgeName: "", taskSummary: "", completionRule: "" });
      await load();
    }
  }

  async function toggle(c: ChallengeRecord) {
    await fetch("/api/challenges", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: c.id, isPublished: !c.isPublished }),
    });
    await load();
  }

  return (
    <Panel
      title="Fitness Challenges & Gamification"
      subtitle="Manage 7/30/90-day challenges, badge rewards, and completion rules"
    >
      {canWrite && (
        <form
          onSubmit={create}
          className="mb-5 grid grid-cols-1 gap-3 rounded-xl border border-white/10 bg-[#071B36] p-4 md:grid-cols-3"
        >
          <input
            className={inputCls}
            placeholder="Challenge Title"
            required
            value={form.title}
            onChange={(e) => setForm({ ...form, title: e.target.value })}
          />
          <select
            className={inputCls}
            value={form.durationDays}
            onChange={(e) =>
              setForm({
                ...form,
                durationDays: Number(e.target.value) as 7 | 14 | 30 | 60 | 90,
              })
            }
          >
            <option value={7}>7-Day Challenge</option>
            <option value={14}>14-Day Challenge</option>
            <option value={30}>30-Day Challenge</option>
            <option value={60}>60-Day Challenge</option>
            <option value={90}>90-Day Challenge</option>
          </select>
          <input
            className={inputCls}
            placeholder="Badge Reward Name"
            required
            value={form.badgeName}
            onChange={(e) => setForm({ ...form, badgeName: e.target.value })}
          />
          <input
            className={inputCls}
            placeholder="Daily Task Summary"
            required
            value={form.taskSummary}
            onChange={(e) => setForm({ ...form, taskSummary: e.target.value })}
          />
          <input
            className={inputCls}
            placeholder="Completion Rule"
            required
            value={form.completionRule}
            onChange={(e) => setForm({ ...form, completionRule: e.target.value })}
          />
          <input
            className={inputCls}
            placeholder="Description"
            required
            value={form.description}
            onChange={(e) => setForm({ ...form, description: e.target.value })}
          />
          <div className="flex justify-end md:col-span-3">
            <button type="submit" className={primaryBtnCls}>
              Publish Challenge
            </button>
          </div>
        </form>
      )}

      <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
        {challenges.map((c) => (
          <div
            key={c.id}
            className="rounded-xl border border-white/10 bg-[#071B36] p-4 text-xs"
          >
            <div className="flex items-start justify-between gap-2">
              <div>
                <h3 className="text-sm font-semibold text-white">{c.title}</h3>
                <p className="text-[#FFD600]">Badge: {c.badgeName}</p>
              </div>
              <Badge tone={c.isPublished ? "teal" : "muted"}>
                {c.durationDays}d • {c.isPublished ? "Live" : "Hidden"}
              </Badge>
            </div>
            <p className="mt-2 text-white/80">{c.description}</p>
            <p className="mt-1.5 text-[#B8C7D9]">Rule: {c.completionRule}</p>
            {canWrite && (
              <div className="mt-3 flex justify-end">
                <button className={secondaryBtnCls} onClick={() => toggle(c)}>
                  {c.isPublished ? "Unpublish" : "Publish"}
                </button>
              </div>
            )}
          </div>
        ))}
      </div>
    </Panel>
  );
}
