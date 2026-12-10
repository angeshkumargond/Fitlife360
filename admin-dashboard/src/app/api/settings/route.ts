import { NextResponse } from "next/server";
import { z } from "zod";
import { withPermission } from "@/lib/auth/api-helper";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";

const GeneralPatchSchema = z.object({
  appName: z.string().min(2).optional(),
  tagline: z.string().min(2).optional(),
  contactEmail: z.string().email().optional(),
  primaryBg: z.string().optional(),
  primaryAccent: z.string().optional(),
  secondaryAccent: z.string().optional(),
  highlight: z.string().optional(),
  supportedLanguages: z.array(z.string()).optional(),
  currency: z.string().min(3).max(3).optional(),
  timeZone: z.string().min(2).optional(),
  maintenanceMode: z.boolean().optional(),
  privacyPolicy: z.string().optional(),
  termsAndConditions: z.string().optional(),
});

export async function GET() {
  return withPermission("analytics.read", async () => {
    const db = readAdminStore();
    return NextResponse.json({ generalSettings: db.generalSettings });
  });
}

export async function PATCH(request: Request) {
  return withPermission("settings.write", async (session) => {
    const patch = GeneralPatchSchema.parse(await request.json());
    const updated = mutateAdminStore(
      (state) => {
        const next = { ...state.generalSettings, ...patch };
        return { nextState: { ...state, generalSettings: next }, result: next };
      },
      {
        adminEmail: session.email,
        action: "GENERAL_SETTINGS_UPDATED",
        entityType: "app_settings",
        entityId: "general",
        details: `Updated settings: ${Object.keys(patch).join(", ")}`,
      }
    );
    return NextResponse.json({ generalSettings: updated });
  });
}
