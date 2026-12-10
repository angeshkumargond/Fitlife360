import { NextResponse } from "next/server";
import { z } from "zod";
import {
  SESSION_COOKIE_NAME,
  signSessionToken,
  verifyPassword,
} from "@/lib/auth/rbac";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";

const LoginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(6),
});

export async function POST(request: Request) {
  try {
    const body = LoginSchema.parse(await request.json());
    const store = readAdminStore();
    const admin = store.adminUsers.find(
      (u) => u.email.toLowerCase() === body.email.toLowerCase()
    );

    if (!admin || !admin.isActive || !verifyPassword(body.password, admin.passwordHash)) {
      return NextResponse.json(
        { error: "Invalid admin credentials or inactive account" },
        { status: 401 }
      );
    }

    const now = new Date().toISOString();
    mutateAdminStore(
      (state) => ({
        nextState: {
          ...state,
          adminUsers: state.adminUsers.map((u) =>
            u.id === admin.id ? { ...u, lastLoginAt: now } : u
          ),
        },
        result: null,
      }),
      {
        adminEmail: admin.email,
        action: "ADMIN_LOGIN",
        entityType: "admin_user",
        entityId: admin.id,
        details: `Signed in with role ${admin.role}`,
      }
    );

    const token = signSessionToken({
      adminId: admin.id,
      email: admin.email,
      fullName: admin.fullName,
      role: admin.role,
    });

    const response = NextResponse.json({
      admin: {
        id: admin.id,
        email: admin.email,
        fullName: admin.fullName,
        role: admin.role,
      },
    });

    response.cookies.set(SESSION_COOKIE_NAME, token, {
      httpOnly: true,
      sameSite: "lax",
      secure: process.env.NODE_ENV === "production",
      path: "/",
      maxAge: 60 * 60 * 24,
    });

    return response;
  } catch (err) {
    return NextResponse.json(
      { error: err instanceof Error ? err.message : "Invalid request" },
      { status: 400 }
    );
  }
}
