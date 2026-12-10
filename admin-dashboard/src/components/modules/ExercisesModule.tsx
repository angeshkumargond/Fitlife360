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
import type { ExerciseRecord } from "@/lib/data/types";

export function ExercisesModule({ canWrite }: { canWrite: boolean }) {
  const [exercises, setExercises] = useState<ExerciseRecord[]>([]);
  const [q, setQ] = useState("");
  const [env, setEnv] = useState("all");
  const [showCreate, setShowCreate] = useState(false);
  const [message, setMessage] = useState<string | null>(null);

  const [form, setForm] = useState({
    name: "",
    nameHi: "",
    description: "",
    category: "Full Body Workout",
    environment: "home" as "home" | "gym" | "both",
    difficulty: "beginner" as "beginner" | "intermediate" | "advanced",
    primaryMuscle: "Chest (Pectorals)",
    equipment: "No Equipment",
    defaultSets: 3,
    defaultReps: "12",
    restDurationSec: 45,
    contraindications: "",
    isPremium: false,
  });

  async function loadExercises() {
    const params = new URLSearchParams({ q, environment: env });
    const res = await fetch(`/api/exercises?${params.toString()}`);
    const data = await res.json();
    if (res.ok) setExercises(data.exercises);
  }

  useEffect(() => {
    loadExercises();
  }, [q, env]);

  async function createExercise(e: React.FormEvent) {
    e.preventDefault();
    setMessage(null);
    const res = await fetch("/api/exercises", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        ...form,
        equipment: form.equipment.split(",").map((s) => s.trim()).filter(Boolean),
        instructions: [
          "Assume a stable starting posture.",
          "Perform the movement slowly with controlled breathing.",
        ],
      }),
    });
    const data = await res.json();
    if (!res.ok) {
      setMessage(data.error || "Failed to add exercise");
      return;
    }
    setMessage(`Added "${data.exercise.name}" to library.`);
    setShowCreate(false);
    setForm({ ...form, name: "", nameHi: "", description: "", contraindications: "" });
    await loadExercises();
  }

  async function togglePublish(ex: ExerciseRecord) {
    await fetch("/api/exercises", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: ex.id, isPublished: !ex.isPublished }),
    });
    await loadExercises();
  }

  async function deleteExercise(id: string) {
    await fetch(`/api/exercises?id=${encodeURIComponent(id)}`, { method: "DELETE" });
    await loadExercises();
  }

  return (
    <div className="space-y-4">
      <Panel
        title="Exercise Library Management"
        subtitle="Add, filter, publish, and configure Home & Gym exercises without app code changes"
        actions={
          canWrite && (
            <button
              className={primaryBtnCls}
              onClick={() => setShowCreate((v) => !v)}
            >
              <Plus className="h-4 w-4" />
              {showCreate ? "Close Form" : "Add Exercise"}
            </button>
          )
        }
      >
        {message && (
          <p className="mb-3 rounded-lg bg-[#16A58A]/20 px-3 py-2 text-xs text-[#16A58A]">
            {message}
          </p>
        )}

        {showCreate && canWrite && (
          <form
            onSubmit={createExercise}
            className="mb-5 grid grid-cols-1 gap-3 rounded-xl border border-[#16A58A]/30 bg-[#071B36] p-4 md:grid-cols-3"
          >
            <input
              className={inputCls}
              placeholder="Exercise Name (e.g. Lunges)"
              required
              value={form.name}
              onChange={(e) => setForm({ ...form, name: e.target.value })}
            />
            <input
              className={inputCls}
              placeholder="Hindi Name (e.g. लंजेस)"
              value={form.nameHi}
              onChange={(e) => setForm({ ...form, nameHi: e.target.value })}
            />
            <input
              className={inputCls}
              placeholder="Category (e.g. Leg Workout)"
              required
              value={form.category}
              onChange={(e) => setForm({ ...form, category: e.target.value })}
            />
            <select
              className={inputCls}
              value={form.environment}
              onChange={(e) =>
                setForm({
                  ...form,
                  environment: e.target.value as "home" | "gym" | "both",
                })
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
              placeholder="Primary Muscle"
              required
              value={form.primaryMuscle}
              onChange={(e) => setForm({ ...form, primaryMuscle: e.target.value })}
            />
            <input
              className={inputCls}
              placeholder="Equipment (comma separated)"
              value={form.equipment}
              onChange={(e) => setForm({ ...form, equipment: e.target.value })}
            />
            <input
              className={inputCls}
              placeholder="Default Sets (e.g. 3)"
              type="number"
              value={form.defaultSets}
              onChange={(e) => setForm({ ...form, defaultSets: Number(e.target.value) })}
            />
            <input
              className={inputCls}
              placeholder="Default Reps (e.g. 12)"
              value={form.defaultReps}
              onChange={(e) => setForm({ ...form, defaultReps: e.target.value })}
            />
            <input
              className={`${inputCls} md:col-span-2`}
              placeholder="Short Description"
              required
              value={form.description}
              onChange={(e) => setForm({ ...form, description: e.target.value })}
            />
            <input
              className={inputCls}
              placeholder="Cautions / Contraindications"
              value={form.contraindications}
              onChange={(e) => setForm({ ...form, contraindications: e.target.value })}
            />
            <div className="flex items-center justify-between md:col-span-3">
              <label className="flex items-center gap-2 text-xs text-[#B8C7D9]">
                <input
                  type="checkbox"
                  checked={form.isPremium}
                  onChange={(e) => setForm({ ...form, isPremium: e.target.checked })}
                />
                Premium Exercise Only
              </label>
              <button type="submit" className={primaryBtnCls}>
                Save Exercise
              </button>
            </div>
          </form>
        )}

        <div className="mb-4 grid grid-cols-1 gap-3 md:grid-cols-2">
          <input
            className={inputCls}
            placeholder="Search exercises or muscles..."
            value={q}
            onChange={(e) => setQ(e.target.value)}
          />
          <select
            className={inputCls}
            value={env}
            onChange={(e) => setEnv(e.target.value)}
          >
            <option value="all">All Environments</option>
            <option value="home">Home Only</option>
            <option value="gym">Gym Only</option>
          </select>
        </div>

        <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
          {exercises.map((ex) => (
            <div
              key={ex.id}
              className="flex flex-col justify-between rounded-xl border border-white/10 bg-[#071B36] p-4"
            >
              <div>
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <h3 className="font-semibold text-white">
                      {ex.name}{" "}
                      {ex.nameHi && (
                        <span className="text-xs font-normal text-[#B8C7D9]">
                          ({ex.nameHi})
                        </span>
                      )}
                    </h3>
                    <p className="text-xs text-[#B8C7D9]">
                      {ex.category} • {ex.primaryMuscle}
                    </p>
                  </div>
                  <div className="flex gap-1">
                    <Badge tone={ex.environment === "gym" ? "blue" : "teal"}>
                      {ex.environment}
                    </Badge>
                    {ex.isPremium && <Badge tone="gold">PRO</Badge>}
                  </div>
                </div>
                <p className="mt-2 text-xs text-white/80">{ex.description}</p>
                <p className="mt-2 text-[11px] text-[#B8C7D9]">
                  {ex.defaultSets} sets × {ex.defaultReps} • Rest {ex.restDurationSec}s •{" "}
                  {ex.equipment.join(", ")}
                </p>
              </div>
              {canWrite && (
                <div className="mt-3 flex items-center justify-end gap-2 border-t border-white/5 pt-2.5">
                  <button
                    className={secondaryBtnCls}
                    onClick={() => togglePublish(ex)}
                  >
                    {ex.isPublished ? "Unpublish" : "Publish"}
                  </button>
                  <button
                    className="inline-flex items-center gap-1 rounded-lg border border-red-400/30 px-2.5 py-1.5 text-xs text-red-300 hover:bg-red-500/15"
                    onClick={() => deleteExercise(ex.id)}
                  >
                    <Trash2 className="h-3.5 w-3.5" />
                    Delete
                  </button>
                </div>
              )}
            </div>
          ))}
        </div>
      </Panel>
    </div>
  );
}
