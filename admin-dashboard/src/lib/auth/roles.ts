import type { AdminRoleSlug, PermissionKey } from "@/lib/data/types";

const ALL_PERMISSIONS: PermissionKey[] = [
  "analytics.read",
  "users.read",
  "users.write",
  "exercises.read",
  "exercises.write",
  "media.write",
  "programs.read",
  "programs.write",
  "nutrition.write",
  "ai.write",
  "cms.write",
  "notifications.write",
  "billing.write",
  "settings.write",
  "admin.manage",
];

export const ROLE_PERMISSIONS: Record<AdminRoleSlug, PermissionKey[]> = {
  super_admin: ALL_PERMISSIONS,
  admin: ALL_PERMISSIONS.filter((p) => p !== "admin.manage"),
  content_manager: [
    "analytics.read",
    "exercises.read",
    "exercises.write",
    "media.write",
    "programs.read",
    "programs.write",
    "nutrition.write",
    "cms.write",
  ],
  fitness_trainer: [
    "analytics.read",
    "exercises.read",
    "exercises.write",
    "media.write",
    "programs.read",
    "programs.write",
  ],
  support_manager: [
    "analytics.read",
    "users.read",
    "users.write",
    "notifications.write",
  ],
  analyst: ["analytics.read", "users.read", "exercises.read", "programs.read"],
};

export const ROLE_LABELS: Record<AdminRoleSlug, string> = {
  super_admin: "Super Admin",
  admin: "Admin",
  content_manager: "Content Manager",
  fitness_trainer: "Fitness Trainer",
  support_manager: "Support Manager",
  analyst: "Analyst",
};
