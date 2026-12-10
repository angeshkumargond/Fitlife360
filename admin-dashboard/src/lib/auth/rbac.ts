import { cookies } from "next/headers";
import type { AdminRoleSlug, PermissionKey } from "../data/types.ts";
import { ROLE_LABELS, ROLE_PERMISSIONS } from "./roles.ts";
import {
  hashPassword,
  verifyPassword,
  signSessionToken,
  verifySessionToken,
  type SessionPayload,
} from "./tokens.ts";

export {
  ROLE_LABELS,
  ROLE_PERMISSIONS,
  hashPassword,
  verifyPassword,
  signSessionToken,
  verifySessionToken,
  type SessionPayload,
};

export const SESSION_COOKIE_NAME = "fitlife_admin_session";

export function hasPermission(role: AdminRoleSlug, permission: PermissionKey): boolean {
  return ROLE_PERMISSIONS[role]?.includes(permission) ?? false;
}

export async function getActiveAdminSession(): Promise<SessionPayload | null> {
  const cookieStore = await cookies();
  const token = cookieStore.get(SESSION_COOKIE_NAME)?.value;
  return verifySessionToken(token);
}

export async function requireAdminPermission(
  permission: PermissionKey
): Promise<{ ok: true; session: SessionPayload } | { ok: false; status: number; error: string }> {
  const session = await getActiveAdminSession();
  if (!session) {
    return { ok: false, status: 401, error: "Authentication required" };
  }
  if (!hasPermission(session.role, permission)) {
    return {
      ok: false,
      status: 403,
      error: `Role '${session.role}' lacks permission '${permission}'`,
    };
  }
  return { ok: true, session };
}
