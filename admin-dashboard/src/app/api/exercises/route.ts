import crypto from "crypto";
import { NextResponse } from "next/server";
import { z } from "zod";
import { withPermission } from "@/lib/auth/api-helper";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";
import type { ExerciseRecord } from "@/lib/data/types";

const ExerciseInputSchema = z.object({
  id: z.string().optional(),
  name: z.string().min(2),
  nameHi: z.string().default(""),
  description: z.string().min(5),
  category: z.string().min(2),
  environment: z.enum(["home", "gym", "both"]),
  difficulty: z.enum(["beginner", "intermediate", "advanced"]),
  primaryMuscle: z.string().min(2),
  secondaryMuscles: z.array(z.string()).default([]),
  equipment: z.array(z.string()).default(["No Equipment"]),
  defaultSets: z.coerce.number().int().min(1).max(20).default(3),
  defaultReps: z.string().min(1).default("12"),
  restDurationSec: z.coerce.number().int().min(5).max(600).default(45),
  instructions: z.array(z.string()).default([]),
  commonMistakes: z.array(z.string()).default([]),
  contraindications: z.string().default(""),
  alternatives: z.array(z.string()).default([]),
  thumbnailUrl: z.string().default(""),
  isPremium: z.boolean().default(false),
  isPublished: z.boolean().default(true),
});

export async function GET(request: Request) {
  return withPermission("exercises.read", async () => {
    const { searchParams } = new URL(request.url);
    const q = (searchParams.get("q") || "").toLowerCase();
    const env = searchParams.get("environment") || "all";
    const diff = searchParams.get("difficulty") || "all";

    const db = readAdminStore();
    const exercises = db.exercises.filter((e) => {
      const matchQ =
        !q ||
        e.name.toLowerCase().includes(q) ||
        e.primaryMuscle.toLowerCase().includes(q) ||
        e.category.toLowerCase().includes(q);
      const matchEnv = env === "all" || e.environment === env || e.environment === "both";
      const matchDiff = diff === "all" || e.difficulty === diff;
      return matchQ && matchEnv && matchDiff;
    });

    return NextResponse.json({ exercises });
  });
}

export async function POST(request: Request) {
  return withPermission("exercises.write", async (session) => {
    const data = ExerciseInputSchema.parse(await request.json());
    const id = `ex-${crypto.randomUUID().slice(0, 8)}`;
    const slug = data.name
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/(^-|-$)/g, "");

    const created: ExerciseRecord = {
      ...data,
      id,
      slug,
      updatedAt: new Date().toISOString(),
    };

    mutateAdminStore(
      (state) => ({
        nextState: { ...state, exercises: [created, ...state.exercises] },
        result: created,
      }),
      {
        adminEmail: session.email,
        action: "EXERCISE_CREATED",
        entityType: "exercise",
        entityId: id,
        details: `Created exercise: ${created.name}`,
      }
    );

    return NextResponse.json({ exercise: created }, { status: 201 });
  });
}

export async function PATCH(request: Request) {
  return withPermission("exercises.write", async (session) => {
    const raw = await request.json();
    const id = z.string().min(1).parse(raw.id);
    const partial = ExerciseInputSchema.partial().parse(raw);

    const updated = mutateAdminStore(
      (state) => {
        const idx = state.exercises.findIndex((e) => e.id === id);
        if (idx === -1) throw new Error("Exercise not found");
        const next: ExerciseRecord = {
          ...state.exercises[idx],
          ...partial,
          id,
          updatedAt: new Date().toISOString(),
        };
        const list = [...state.exercises];
        list[idx] = next;
        return { nextState: { ...state, exercises: list }, result: next };
      },
      {
        adminEmail: session.email,
        action: "EXERCISE_UPDATED",
        entityType: "exercise",
        entityId: id,
        details: `Updated exercise fields: ${Object.keys(partial).join(", ")}`,
      }
    );

    return NextResponse.json({ exercise: updated });
  });
}

export async function DELETE(request: Request) {
  return withPermission("exercises.write", async (session) => {
    const { searchParams } = new URL(request.url);
    const id = searchParams.get("id");
    if (!id) throw new Error("Missing exercise id");

    mutateAdminStore(
      (state) => ({
        nextState: {
          ...state,
          exercises: state.exercises.filter((e) => e.id !== id),
          mediaAssets: state.mediaAssets.filter((m) => m.exerciseId !== id),
        },
        result: true,
      }),
      {
        adminEmail: session.email,
        action: "EXERCISE_DELETED",
        entityType: "exercise",
        entityId: id,
        details: `Deleted exercise ${id}`,
      }
    );

    return NextResponse.json({ deleted: true });
  });
}
