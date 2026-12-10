import crypto from "crypto";
import { NextResponse } from "next/server";
import { z } from "zod";
import { withPermission } from "@/lib/auth/api-helper";
import { hashPassword, ROLE_LABELS, ROLE_PERMISSIONS } from "@/lib/auth/rbac";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";

const CreateAdminSchema = z.object({
  email: z.string().email(),
  fullName: z.string().min(2),
  password: z.string().min(8),
  role: z.enum([
    "super_admin",
    "admin",
    "content_manager",
    "fitness_trainer",
    "support_manager",
    "analyst",
  ]),
});

export async function GET() {
  return withPermission("admin.manage", async () => {
    const db = readAdminStore();
    return NextResponse.json({
      adminUsers: db.adminUsers.map(({ passwordHash: _ph, ...safe }) => safe),
      roles: Object.entries(ROLE_LABELS).map(([slug, name]) => ({
        slug,
        name,
        permissions: ROLE_PERMISSIONS[slug as keyof typeof ROLE_PERMISSIONS],
      })),
      auditLogs: db.auditLogs,
    });
  });
}

export async function POST(request: Request) {
  return withPermission("admin.manage", async (session) => {
    const data = CreateAdminSchema.parse(await request.json());
    const id = `adm-${crypto.randomUUID().slice(0, 8)}`;

    const created = mutateAdminStore(
      (state) => {
        if (state.adminUsers.some((u) => u.email.toLowerCase() === data.email.toLowerCase())) {
          throw new Error("Admin email already exists");
        }
        const nextUser = {
          id,
          email: data.email,
          fullName: data.fullName,
          passwordHash: hashPassword(data.password),
          role: data.role,
          isActive: true,
          lastLoginAt: null,
          createdAt: new Date().toISOString(),
        };
        return {
          nextState: { ...state, adminUsers: [...state.adminUsers, nextUser] },
          result: {
            id: nextUser.id,
            email: nextUser.email,
            fullName: nextUser.fullName,
            role: nextUser.role,
            isActive: nextUser.isActive,
          },
        };
      },
      {
        adminEmail: session.email,
        action: "ADMIN_USER_CREATED",
        entityType: "admin_user",
        entityId: id,
        details: `Created admin ${data.email} with role ${data.role}`,
      }
    );

    return NextResponse.json({ adminUser: created }, { status: 201 });
  });
}
