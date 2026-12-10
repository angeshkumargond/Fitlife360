import { z } from "zod";
import { createCollectionHandlers } from "@/lib/data/collection-crud";

const ProgramSchema = z.object({
  title: z.string().min(2),
  titleHi: z.string().default(""),
  description: z.string().min(5),
  goal: z.string().min(2),
  environment: z.enum(["home", "gym", "both"]),
  difficulty: z.enum(["beginner", "intermediate", "advanced"]),
  durationDays: z.coerce.number().int().min(1).max(365),
  daysPerWeek: z.coerce.number().int().min(1).max(7).default(4),
  sessionMinutes: z.coerce.number().int().min(5).max(180).default(25),
  isPremium: z.boolean().default(false),
  isPublished: z.boolean().default(true),
  days: z
    .array(
      z.object({
        dayNumber: z.number().int().min(1),
        title: z.string(),
        isRestDay: z.boolean(),
        exerciseIds: z.array(z.string()),
      })
    )
    .default([]),
});

export const { GET, POST, PATCH, DELETE } = createCollectionHandlers({
  key: "programs",
  responseKey: "programs",
  readPermission: "programs.read",
  writePermission: "programs.write",
  idPrefix: "prg",
  entityType: "program",
  schema: ProgramSchema,
  buildExtraFields: (input) =>
    typeof input.title === "string"
      ? {
          slug: input.title
            .toLowerCase()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/(^-|-$)/g, ""),
        }
      : {},
});
