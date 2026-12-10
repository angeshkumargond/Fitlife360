import { redirect } from "next/navigation";
import { getActiveAdminSession, ROLE_PERMISSIONS } from "@/lib/auth/rbac";
import { AdminShell } from "@/components/AdminShell";

export default async function HomePage() {
  const session = await getActiveAdminSession();
  if (!session) {
    redirect("/login");
  }

  return (
    <AdminShell
      admin={{
        email: session.email,
        fullName: session.fullName,
        role: session.role,
      }}
      permissions={ROLE_PERMISSIONS[session.role]}
    />
  );
}
