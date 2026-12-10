import { z } from "zod";
import { createCollectionHandlers } from "@/lib/data/collection-crud";

const FoodSchema = z.object({
  name: z.string().min(2),
  nameHi: z.string().default(""),
  category: z.string().min(2),
  isIndianStaple: z.boolean().default(true),
  dietTags: z.array(z.string()).default(["vegetarian"]),
  servingLabel: z.string().min(1),
  servingGrams: z.coerce.number().positive(),
  caloriesKcal: z.coerce.number().min(0),
  proteinG: z.coerce.number().min(0),
  carbsG: z.coerce.number().min(0),
  fatG: z.coerce.number().min(0),
  fiberG: z.coerce.number().min(0).default(0),
  sourceReference: z.string().default("IFCT / Verified Admin Entry"),
  isVerified: z.boolean().default(true),
});

export const { GET, POST, PATCH, DELETE } = createCollectionHandlers({
  key: "foods",
  responseKey: "foods",
  readPermission: "analytics.read",
  writePermission: "nutrition.write",
  idPrefix: "fd",
  entityType: "food",
  schema: FoodSchema,
});
