import { z } from "zod";
import { createCollectionHandlers } from "@/lib/data/collection-crud";

const ChallengeSchema = z.object({
  title: z.string().min(2),
  titleHi: z.string().default(""),
  description: z.string().min(5),
  durationDays: z.coerce.number().refine((v) => [7, 14, 30, 60, 90].includes(v), {
    message: "Duration must be 7, 14, 30, 60, or 90 days",
  }),
  category: z.string().min(2),
  badgeName: z.string().min(2),
  taskSummary: z.string().min(2),
  completionRule: z.string().min(2),
  isPremium: z.boolean().default(false),
  isPublished: z.boolean().default(true),
});

export const { GET, POST, PATCH, DELETE } = createCollectionHandlers({
  key: "challenges",
  responseKey: "challenges",
  readPermission: "programs.read",
  writePermission: "programs.write",
  idPrefix: "chg",
  entityType: "challenge",
  schema: ChallengeSchema,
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
