import { NextResponse } from "next/server";
import { requireAdminPermission } from "@/lib/auth/rbac";
import type { PermissionKey } from "@/lib/data/types";

export async function withPermission(
  permission: PermissionKey,
  handler: (session: {
    adminId: string;
    email: string;
    fullName: string;
    role: string;
  }) => Promise<NextResponse> | NextResponse
): Promise<NextResponse> {
  const auth = await requireAdminPermission(permission);
  if (!auth.ok) {
    return NextResponse.json({ error: auth.error }, { status: auth.status });
  }
  try {
    return await handler(auth.session);
  } catch (err) {
    return NextResponse.json(
      { error: err instanceof Error ? err.message : "Internal server error" },
      { status: 400 }
    );
  }
}
