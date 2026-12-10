import { NextResponse } from "next/server";
import { z } from "zod";
import { withPermission } from "@/lib/auth/api-helper";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";

const PatchUserSchema = z.object({
  id: z.string().min(1),
  accountStatus: z.enum(["active", "restricted", "deactivated"]).optional(),
  subscriptionTier: z.enum(["free", "premium"]).optional(),
});

export async function GET(request: Request) {
  return withPermission("users.read", async () => {
    const { searchParams } = new URL(request.url);
    const q = (searchParams.get("q") || "").toLowerCase();
    const status = searchParams.get("status") || "all";
    const tier = searchParams.get("tier") || "all";

    const db = readAdminStore();
    const filtered = db.users.filter((u) => {
      const matchesQuery =
        !q || u.fullName.toLowerCase().includes(q) || u.email.toLowerCase().includes(q);
      const matchesStatus = status === "all" || u.accountStatus === status;
      const matchesTier = tier === "all" || u.subscriptionTier === tier;
      return matchesQuery && matchesStatus && matchesTier;
    });
    return NextResponse.json({ users: filtered });
  });
}

export async function PATCH(request: Request) {
  return withPermission("users.write", async (session) => {
    const payload = PatchUserSchema.parse(await request.json());
    const updated = mutateAdminStore(
      (state) => {
        const idx = state.users.findIndex((u) => u.id === payload.id);
        if (idx === -1) throw new Error("User not found");
        const nextUser = {
          ...state.users[idx],
          ...(payload.accountStatus ? { accountStatus: payload.accountStatus } : {}),
          ...(payload.subscriptionTier ? { subscriptionTier: payload.subscriptionTier } : {}),
        };
        const nextUsers = [...state.users];
        nextUsers[idx] = nextUser;
        return { nextState: { ...state, users: nextUsers }, result: nextUser };
      },
      {
        adminEmail: session.email,
        action: "USER_UPDATED",
        entityType: "user",
        entityId: payload.id,
        details: JSON.stringify(payload),
      }
    );
    return NextResponse.json({ user: updated });
  });
}
