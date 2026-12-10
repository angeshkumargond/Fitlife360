import { redirect } from "next/navigation";
import { getActiveAdminSession } from "@/lib/auth/rbac";
import { AdminLoginForm } from "@/components/AdminLoginForm";

export default async function LoginPage() {
  const session = await getActiveAdminSession();
  if (session) {
    redirect("/");
  }

  return (
    <main className="flex min-h-screen flex-col items-center justify-center bg-[#071B36] p-4">
      <AdminLoginForm />
    </main>
  );
}
