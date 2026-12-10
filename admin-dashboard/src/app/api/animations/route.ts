import crypto from "crypto";
import { NextResponse } from "next/server";
import { z } from "zod";
import { withPermission } from "@/lib/auth/api-helper";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";
import type { ExerciseMediaRecord } from "@/lib/data/types";

const MediaInputSchema = z.object({
  id: z.string().optional(),
  exerciseId: z.string().min(1),
  mediaStyle: z.enum(["real_human", "3d_character", "muscle_highlight"]),
  characterGender: z.enum(["male", "female", "neutral"]).default("neutral"),
  cameraAngle: z.enum(["front", "side", "360"]).default("front"),
  assetType: z.enum(["mp4", "webm", "glb", "image"]),
  qualityTier: z.enum(["sd", "hd", "uhd"]).default("hd"),
  url: z.string().default(""),
  isVerifiedBiomechanics: z.boolean().default(false),
  isEnabled: z.boolean().default(false),
});

export async function GET() {
  return withPermission("exercises.read", async () => {
    const db = readAdminStore();
    return NextResponse.json({
      mediaAssets: db.mediaAssets,
      exercises: db.exercises.map((e) => ({ id: e.id, name: e.name })),
    });
  });
}

export async function POST(request: Request) {
  return withPermission("media.write", async (session) => {
    const data = MediaInputSchema.parse(await request.json());
    const id = `med-${crypto.randomUUID().slice(0, 8)}`;

    const created = mutateAdminStore(
      (state) => {
        const ex = state.exercises.find((e) => e.id === data.exerciseId);
        if (!ex) throw new Error("Target exercise not found");
        // Enforce safety rule: cannot enable unverified biomechanics asset without URL
        const safeEnabled = Boolean(data.url.trim()) && data.isVerifiedBiomechanics && data.isEnabled;
        const record: ExerciseMediaRecord = {
          ...data,
          id,
          exerciseName: ex.name,
          isEnabled: safeEnabled,
          updatedAt: new Date().toISOString(),
        };
        return {
          nextState: { ...state, mediaAssets: [record, ...state.mediaAssets] },
          result: record,
        };
      },
      {
        adminEmail: session.email,
        action: "MEDIA_ASSET_CREATED",
        entityType: "exercise_media",
        entityId: id,
        details: `${data.mediaStyle} (${data.assetType}) for exercise ${data.exerciseId}`,
      }
    );

    return NextResponse.json({ mediaAsset: created }, { status: 201 });
  });
}

export async function PATCH(request: Request) {
  return withPermission("media.write", async (session) => {
    const raw = await request.json();
    const id = z.string().min(1).parse(raw.id);
    const partial = MediaInputSchema.partial().parse(raw);

    const updated = mutateAdminStore(
      (state) => {
        const idx = state.mediaAssets.findIndex((m) => m.id === id);
        if (idx === -1) throw new Error("Media asset not found");
        const merged = { ...state.mediaAssets[idx], ...partial };
        if (merged.isEnabled && (!merged.url.trim() || !merged.isVerifiedBiomechanics)) {
          throw new Error(
            "An asset can only be enabled once a valid URL is provided and biomechanics are marked verified."
          );
        }
        merged.updatedAt = new Date().toISOString();
        const nextList = [...state.mediaAssets];
        nextList[idx] = merged;
        return { nextState: { ...state, mediaAssets: nextList }, result: merged };
      },
      {
        adminEmail: session.email,
        action: "MEDIA_ASSET_UPDATED",
        entityType: "exercise_media",
        entityId: id,
        details: `Updated animation/video asset ${id}`,
      }
    );

    return NextResponse.json({ mediaAsset: updated });
  });
}

export async function DELETE(request: Request) {
  return withPermission("media.write", async (session) => {
    const { searchParams } = new URL(request.url);
    const id = searchParams.get("id");
    if (!id) throw new Error("Missing media asset id");

    mutateAdminStore(
      (state) => ({
        nextState: {
          ...state,
          mediaAssets: state.mediaAssets.filter((m) => m.id !== id),
        },
        result: true,
      }),
      {
        adminEmail: session.email,
        action: "MEDIA_ASSET_DELETED",
        entityType: "exercise_media",
        entityId: id,
        details: `Deleted media asset ${id}`,
      }
    );

    return NextResponse.json({ deleted: true });
  });
}
