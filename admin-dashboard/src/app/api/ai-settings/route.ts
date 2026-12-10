import { NextResponse } from "next/server";
import { z } from "zod";
import { withPermission } from "@/lib/auth/api-helper";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";

const AiPatchSchema = z.object({
  provider: z.string().min(2).optional(),
  modelName: z.string().min(2).optional(),
  systemInstructions: z.string().min(5).optional(),
  safetyInstructions: z.string().min(5).optional(),
  dailyFreeLimit: z.coerce.number().int().min(0).max(500).optional(),
  dailyPremiumLimit: z.coerce.number().int().min(0).max(2000).optional(),
  isCoachEnabled: z.boolean().optional(),
  isFoodPhotoEnabled: z.boolean().optional(),
});

export async function GET() {
  return withPermission("analytics.read", async () => {
    const db = readAdminStore();
    return NextResponse.json({
      aiSettings: {
        ...db.aiSettings,
        apiKeyConfigured: Boolean(process.env.LLM_API_KEY),
      },
    });
  });
}

export async function PATCH(request: Request) {
  return withPermission("ai.write", async (session) => {
    const patch = AiPatchSchema.parse(await request.json());
    const updated = mutateAdminStore(
      (state) => {
        const next = {
          ...state.aiSettings,
          ...patch,
          apiKeyConfigured: Boolean(process.env.LLM_API_KEY),
        };
        return { nextState: { ...state, aiSettings: next }, result: next };
      },
      {
        adminEmail: session.email,
        action: "AI_SETTINGS_UPDATED",
        entityType: "ai_settings",
        entityId: "singleton",
        details: `Updated AI config keys: ${Object.keys(patch).join(", ")}`,
      }
    );
    return NextResponse.json({ aiSettings: updated });
  });
}
