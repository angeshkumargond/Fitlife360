"use client";

import React, { useEffect, useState } from "react";
import { Box, CheckCircle2, Film, ShieldAlert, Trash2 } from "lucide-react";
import {
  Badge,
  inputCls,
  Panel,
  primaryBtnCls,
  secondaryBtnCls,
} from "@/components/ui/Primitives";
import type { ExerciseMediaRecord } from "@/lib/data/types";

export function AnimationsModule({ canWrite }: { canWrite: boolean }) {
  const [assets, setAssets] = useState<ExerciseMediaRecord[]>([]);
  const [exercises, setExercises] = useState<Array<{ id: string; name: string }>>([]);
  const [preview, setPreview] = useState<ExerciseMediaRecord | null>(null);
  const [error, setError] = useState<string | null>(null);

  const [form, setForm] = useState({
    exerciseId: "",
    mediaStyle: "3d_character" as "real_human" | "3d_character" | "muscle_highlight",
    characterGender: "male" as "male" | "female" | "neutral",
    cameraAngle: "front" as "front" | "side" | "360",
    assetType: "glb" as "mp4" | "webm" | "glb" | "image",
    qualityTier: "hd" as "sd" | "hd" | "uhd",
    url: "",
    isVerifiedBiomechanics: false,
    isEnabled: false,
  });

  async function load() {
    const res = await fetch("/api/animations");
    const data = await res.json();
    if (res.ok) {
      setAssets(data.mediaAssets);
      setExercises(data.exercises);
      if (!form.exerciseId && data.exercises.length > 0) {
        setForm((f) => ({ ...f, exerciseId: data.exercises[0].id }));
      }
    }
  }

  useEffect(() => {
    load();
  }, []);

  async function addMedia(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    const res = await fetch("/api/animations", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(form),
    });
    const data = await res.json();
    if (!res.ok) {
      setError(data.error || "Failed to add media asset");
      return;
    }
    setForm((f) => ({ ...f, url: "", isVerifiedBiomechanics: false, isEnabled: false }));
    await load();
  }

  async function toggleAsset(asset: ExerciseMediaRecord) {
    setError(null);
    const res = await fetch("/api/animations", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        id: asset.id,
        isEnabled: !asset.isEnabled,
        isVerifiedBiomechanics: asset.isVerifiedBiomechanics,
      }),
    });
    const data = await res.json();
    if (!res.ok) setError(data.error);
    await load();
  }

  async function verifyAsset(asset: ExerciseMediaRecord) {
    setError(null);
    await fetch("/api/animations", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        id: asset.id,
        isVerifiedBiomechanics: !asset.isVerifiedBiomechanics,
      }),
    });
    await load();
  }

  async function deleteAsset(id: string) {
    await fetch(`/api/animations?id=${encodeURIComponent(id)}`, { method: "DELETE" });
    await load();
  }

  return (
    <div className="space-y-4">
      <Panel
        title="3D Animation & Video Media Manager"
        subtitle="Manage MP4/WebM trainer videos, Blender/Rokoko Male & Female GLB characters, and Muscle Highlights"
      >
        <div className="mb-4 flex items-start gap-2 rounded-xl border border-[#FFD600]/30 bg-[#FFD600]/10 p-3 text-xs text-[#FFD600]">
          <ShieldAlert className="mt-0.5 h-4 w-4 shrink-0" />
          <span>
            Biomechanics Safety Policy: Assets cannot be enabled for users until a real CDN URL is assigned AND a fitness professional marks biomechanics verified. Unassigned exercises display an honest placeholder in the mobile app.
          </span>
        </div>

        {error && (
          <p className="mb-3 rounded-lg bg-red-500/20 px-3 py-2 text-xs text-red-200">
            {error}
          </p>
        )}

        {canWrite && (
          <form
            onSubmit={addMedia}
            className="mb-5 grid grid-cols-1 gap-3 rounded-xl border border-white/10 bg-[#071B36] p-4 md:grid-cols-3"
          >
            <select
              className={inputCls}
              value={form.exerciseId}
              onChange={(e) => setForm({ ...form, exerciseId: e.target.value })}
            >
              {exercises.map((ex) => (
                <option key={ex.id} value={ex.id}>
                  {ex.name}
                </option>
              ))}
            </select>
            <select
              className={inputCls}
              value={form.mediaStyle}
              onChange={(e) =>
                setForm({
                  ...form,
                  mediaStyle: e.target.value as
                    | "real_human"
                    | "3d_character"
                    | "muscle_highlight",
                })
              }
            >
              <option value="real_human">Real Human Trainer Video</option>
              <option value="3d_character">3D Animated Character</option>
              <option value="muscle_highlight">3D Muscle & Skeleton Highlight</option>
            </select>
            <select
              className={inputCls}
              value={form.assetType}
              onChange={(e) =>
                setForm({
                  ...form,
                  assetType: e.target.value as "mp4" | "webm" | "glb" | "image",
                })
              }
            >
              <option value="mp4">MP4 Video</option>
              <option value="webm">WebM Video</option>
              <option value="glb">GLB / glTF 3D Model</option>
              <option value="image">Image / Thumbnail</option>
            </select>
            <select
              className={inputCls}
              value={form.characterGender}
              onChange={(e) =>
                setForm({
                  ...form,
                  characterGender: e.target.value as "male" | "female" | "neutral",
                })
              }
            >
              <option value="male">Male 3D Character</option>
              <option value="female">Female 3D Character</option>
              <option value="neutral">Neutral / Human</option>
            </select>
            <select
              className={inputCls}
              value={form.cameraAngle}
              onChange={(e) =>
                setForm({
                  ...form,
                  cameraAngle: e.target.value as "front" | "side" | "360",
                })
              }
            >
              <option value="front">Front View</option>
              <option value="side">Side View</option>
              <option value="360">360-Degree View</option>
            </select>
            <select
              className={inputCls}
              value={form.qualityTier}
              onChange={(e) =>
                setForm({
                  ...form,
                  qualityTier: e.target.value as "sd" | "hd" | "uhd",
                })
              }
            >
              <option value="sd">SD (Low Bandwidth)</option>
              <option value="hd">HD (1080p)</option>
              <option value="uhd">UHD</option>
            </select>
            <input
              className={`${inputCls} md:col-span-2`}
              placeholder="CDN / Supabase Storage Asset URL (leave blank if awaiting studio render)"
              value={form.url}
              onChange={(e) => setForm({ ...form, url: e.target.value })}
            />
            <div className="flex items-center justify-end">
              <button type="submit" className={primaryBtnCls}>
                Register Media Asset
              </button>
            </div>
          </form>
        )}

        <div className="space-y-2.5">
          {assets.map((m) => (
            <div
              key={m.id}
              className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-white/10 bg-[#071B36] p-3.5 text-xs"
            >
              <div className="flex items-center gap-3">
                <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-[#102A43] text-[#16A58A]">
                  {m.assetType === "glb" ? <Box className="h-5 w-5" /> : <Film className="h-5 w-5" />}
                </div>
                <div>
                  <p className="font-semibold text-white">
                    {m.exerciseName} —{" "}
                    <span className="text-[#16A58A]">{m.mediaStyle}</span>
                  </p>
                  <p className="text-[#B8C7D9]">
                    {m.assetType.toUpperCase()} • {m.characterGender} • {m.cameraAngle} view •{" "}
                    {m.qualityTier.toUpperCase()}
                  </p>
                  <p className="text-[11px] text-[#B8C7D9]/70">
                    {m.url ? m.url : "No asset uploaded yet (placeholder active in app)"}
                  </p>
                </div>
              </div>
              <div className="flex flex-wrap items-center gap-2">
                <Badge tone={m.isVerifiedBiomechanics ? "teal" : "gold"}>
                  {m.isVerifiedBiomechanics ? "Form Verified" : "Pending Verification"}
                </Badge>
                <Badge tone={m.isEnabled ? "blue" : "muted"}>
                  {m.isEnabled ? "Enabled" : "Disabled"}
                </Badge>
                <button className={secondaryBtnCls} onClick={() => setPreview(m)}>
                  Preview
                </button>
                {canWrite && (
                  <>
                    <button className={secondaryBtnCls} onClick={() => verifyAsset(m)}>
                      <CheckCircle2 className="h-3.5 w-3.5" />
                      {m.isVerifiedBiomechanics ? "Unverify" : "Verify Form"}
                    </button>
                    <button className={secondaryBtnCls} onClick={() => toggleAsset(m)}>
                      {m.isEnabled ? "Disable" : "Enable"}
                    </button>
                    <button
                      className="rounded-lg border border-red-400/30 p-1.5 text-red-300 hover:bg-red-500/15"
                      onClick={() => deleteAsset(m.id)}
                      aria-label="Delete media"
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                    </button>
                  </>
                )}
              </div>
            </div>
          ))}
        </div>
      </Panel>

      {preview && (
        <Panel
          title={`Asset Preview: ${preview.exerciseName}`}
          actions={
            <button className={secondaryBtnCls} onClick={() => setPreview(null)}>
              Close
            </button>
          }
        >
          {preview.url ? (
            preview.assetType === "mp4" || preview.assetType === "webm" ? (
              <video src={preview.url} controls className="max-h-72 w-full rounded-xl bg-black" />
            ) : (
              <div className="rounded-xl bg-[#071B36] p-4 text-xs text-[#B8C7D9]">
                3D / Image Asset URL: <code className="text-white">{preview.url}</code>
              </div>
            )
          ) : (
            <div className="rounded-xl border border-dashed border-white/20 bg-[#071B36] p-8 text-center text-xs text-[#B8C7D9]">
              Approved demonstration pending studio upload (Blender / Rokoko mocap pipeline).
            </div>
          )}
        </Panel>
      )}
    </div>
  );
}
