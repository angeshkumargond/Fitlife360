import { z } from "zod";
import { createCollectionHandlers } from "@/lib/data/collection-crud";

const NotificationSchema = z.object({
  title: z.string().min(2),
  body: z.string().min(3),
  targetAudience: z.enum(["all", "free", "premium", "beginners", "inactive"]).default("all"),
  scheduledFor: z.string().nullable().default(null),
  status: z.enum(["draft", "scheduled", "sent"]).default("sent"),
});

export const { GET, POST, PATCH, DELETE } = createCollectionHandlers({
  key: "notifications",
  responseKey: "notifications",
  readPermission: "analytics.read",
  writePermission: "notifications.write",
  idPrefix: "ntf",
  entityType: "notification",
  schema: NotificationSchema,
  buildExtraFields: () => ({ createdAt: new Date().toISOString() }),
});
