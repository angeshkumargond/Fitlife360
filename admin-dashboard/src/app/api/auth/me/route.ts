import { NextResponse } from "next/server";
import { getActiveAdminSession, ROLE_PERMISSIONS } from "@/lib/auth/rbac";

export async function GET() {
  const session = await getActiveAdminSession();
  if (!session) {
    return NextResponse.json({ error: "Not authenticated" }, { status: 401 });
  }
  return NextResponse.json({
    admin: session,
    permissions: ROLE_PERMISSIONS[session.role],
  });
}
