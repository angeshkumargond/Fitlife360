import { z } from "zod";
import { createCollectionHandlers } from "@/lib/data/collection-crud";

const CmsSchema = z.object({
  contentType: z.enum(["banner", "tip", "quote", "article", "faq", "policy", "announcement"]),
  title: z.string().min(2),
  titleHi: z.string().default(""),
  body: z.string().min(2),
  isPublished: z.boolean().default(true),
});

export const { GET, POST, PATCH, DELETE } = createCollectionHandlers({
  key: "cmsPages",
  responseKey: "cmsPages",
  readPermission: "analytics.read",
  writePermission: "cms.write",
  idPrefix: "cms",
  entityType: "cms_content",
  schema: CmsSchema,
  buildExtraFields: (input) => ({
    updatedAt: new Date().toISOString(),
    ...(typeof input.title === "string"
      ? {
          slug: input.title
            .toLowerCase()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/(^-|-$)/g, ""),
        }
      : {}),
  }),
});
