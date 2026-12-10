"use client";

import React, { useState } from "react";
import { useRouter } from "next/navigation";
import {
  Award,
  BarChart3,
  Bell,
  Bot,
  CreditCard,
  Dumbbell,
  FileText,
  Film,
  Layers,
  LogOut,
  Menu,
  Settings,
  Shield,
  Users,
  Utensils,
  X,
} from "lucide-react";
import type { AdminRoleSlug, PermissionKey } from "@/lib/data/types";
import { ROLE_LABELS } from "@/lib/auth/roles";
import { OverviewModule } from "@/components/modules/OverviewModule";
import { UsersModule } from "@/components/modules/UsersModule";
import { ExercisesModule } from "@/components/modules/ExercisesModule";
import { AnimationsModule } from "@/components/modules/AnimationsModule";
import {
  ChallengesModule,
  ProgramsModule,
} from "@/components/modules/ProgramsChallengesModule";
import { NutritionModule } from "@/components/modules/NutritionModule";
import {
  AiCoachConfigModule,
  CmsModule,
  NotificationsModule,
} from "@/components/modules/AiCmsNotificationsModule";
import {
  GeneralSettingsModule,
  RbacAuditModule,
  SubscriptionsModule,
} from "@/components/modules/BillingSettingsRbacModule";

type TabId =
  | "overview"
  | "users"
  | "exercises"
  | "animations"
  | "programs"
  | "nutrition"
  | "ai"
  | "challenges"
  | "cms"
  | "notifications"
  | "subscriptions"
  | "settings"
  | "rbac";

const NAV_ITEMS: Array<{
  id: TabId;
  label: string;
  icon: React.ComponentType<{ className?: string }>;
  requiredPermission: PermissionKey;
}> = [
  { id: "overview", label: "Overview & Analytics", icon: BarChart3, requiredPermission: "analytics.read" },
  { id: "users", label: "Users", icon: Users, requiredPermission: "users.read" },
  { id: "exercises", label: "Exercises", icon: Dumbbell, requiredPermission: "exercises.read" },
  { id: "animations", label: "3D & Video Media", icon: Film, requiredPermission: "exercises.read" },
  { id: "programs", label: "Workout Programs", icon: Layers, requiredPermission: "programs.read" },
  { id: "nutrition", label: "Indian Nutrition DB", icon: Utensils, requiredPermission: "analytics.read" },
  { id: "ai", label: "AI Coach Config", icon: Bot, requiredPermission: "analytics.read" },
  { id: "challenges", label: "Challenges", icon: Award, requiredPermission: "programs.read" },
  { id: "cms", label: "CMS & Content", icon: FileText, requiredPermission: "analytics.read" },
  { id: "notifications", label: "Notifications", icon: Bell, requiredPermission: "analytics.read" },
  { id: "subscriptions", label: "Subscriptions", icon: CreditCard, requiredPermission: "analytics.read" },
  { id: "settings", label: "General Settings", icon: Settings, requiredPermission: "analytics.read" },
  { id: "rbac", label: "Roles & Audit Logs", icon: Shield, requiredPermission: "admin.manage" },
];

export function AdminShell({
  admin,
  permissions,
}: {
  admin: { email: string; fullName: string; role: AdminRoleSlug };
  permissions: PermissionKey[];
}) {
  const router = useRouter();
  const [activeTab, setActiveTab] = useState<TabId>("overview");
  const [mobileOpen, setMobileOpen] = useState(false);

  const has = (p: PermissionKey) => permissions.includes(p);
  const visibleNav = NAV_ITEMS.filter((item) => has(item.requiredPermission));

  async function logout() {
    await fetch("/api/auth/logout", { method: "POST" });
    router.push("/login");
    router.refresh();
  }

  function renderContent() {
    switch (activeTab) {
      case "overview":
        return <OverviewModule />;
      case "users":
        return <UsersModule canWrite={has("users.write")} />;
      case "exercises":
        return <ExercisesModule canWrite={has("exercises.write")} />;
      case "animations":
        return <AnimationsModule canWrite={has("media.write")} />;
      case "programs":
        return <ProgramsModule canWrite={has("programs.write")} />;
      case "nutrition":
        return <NutritionModule canWrite={has("nutrition.write")} />;
      case "ai":
        return <AiCoachConfigModule canWrite={has("ai.write")} />;
      case "challenges":
        return <ChallengesModule canWrite={has("programs.write")} />;
      case "cms":
        return <CmsModule canWrite={has("cms.write")} />;
      case "notifications":
        return <NotificationsModule canWrite={has("notifications.write")} />;
      case "subscriptions":
        return <SubscriptionsModule canWrite={has("billing.write")} />;
      case "settings":
        return <GeneralSettingsModule canWrite={has("settings.write")} />;
      case "rbac":
        return <RbacAuditModule />;
    }
  }

  return (
    <div className="flex min-h-screen bg-[#071B36] text-white">
      {/* Sidebar */}
      <aside
        className={`fixed inset-y-0 left-0 z-40 w-64 transform border-r border-white/10 bg-[#102A43] p-4 transition-transform lg:static lg:translate-x-0 ${
          mobileOpen ? "translate-x-0" : "-translate-x-full"
        }`}
      >
        <div className="mb-6 flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#16A58A] text-white">
              <Dumbbell className="h-5 w-5" />
            </div>
            <div>
              <p className="text-sm font-bold">FITLIFE 360</p>
              <p className="text-[11px] text-[#B8C7D9]">Admin Console</p>
            </div>
          </div>
          <button
            className="lg:hidden"
            onClick={() => setMobileOpen(false)}
            aria-label="Close sidebar"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <nav className="space-y-1">
          {visibleNav.map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                onClick={() => {
                  setActiveTab(item.id);
                  setMobileOpen(false);
                }}
                className={`flex w-full items-center gap-2.5 rounded-xl px-3 py-2 text-left text-xs font-medium transition ${
                  active
                    ? "bg-[#16A58A] text-white"
                    : "text-[#B8C7D9] hover:bg-white/5 hover:text-white"
                }`}
              >
                <Icon className="h-4 w-4 shrink-0" />
                {item.label}
              </button>
            );
          })}
        </nav>
      </aside>

      {/* Main Content */}
      <div className="flex min-w-0 flex-1 flex-col">
        <header className="flex items-center justify-between border-b border-white/10 bg-[#102A43]/70 px-4 py-3 backdrop-blur">
          <div className="flex items-center gap-3">
            <button
              className="rounded-lg border border-white/15 p-1.5 lg:hidden"
              onClick={() => setMobileOpen(true)}
              aria-label="Open menu"
            >
              <Menu className="h-5 w-5" />
            </button>
            <div>
              <p className="text-xs font-semibold text-white">{admin.fullName}</p>
              <p className="text-[11px] text-[#16A58A]">
                Role: {ROLE_LABELS[admin.role]}
              </p>
            </div>
          </div>
          <button
            onClick={logout}
            className="inline-flex items-center gap-1.5 rounded-lg border border-white/15 px-3 py-1.5 text-xs text-[#B8C7D9] hover:border-white/30 hover:text-white"
          >
            <LogOut className="h-3.5 w-3.5" />
            Sign Out
          </button>
        </header>

        <main className="mx-auto w-full max-w-6xl flex-1 p-4 md:p-6">
          {renderContent()}
        </main>
      </div>
    </div>
  );
}
