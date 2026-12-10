import { NextResponse } from "next/server";
import { withPermission } from "@/lib/auth/api-helper";
import { isSupabaseConfigured, readAdminStore } from "@/lib/data/store";

export async function GET() {
  return withPermission("analytics.read", async () => {
    const db = readAdminStore();
    const totalUsers = db.users.length;
    const activeUsers = db.users.filter((u) => u.accountStatus === "active").length;
    const premiumUsers = db.users.filter((u) => u.subscriptionTier === "premium").length;
    const totalCompletedWorkouts = db.users.reduce((sum, u) => sum + u.workoutsCompleted, 0);
    const verifiedAnimations = db.mediaAssets.filter((m) => m.isVerifiedBiomechanics && m.isEnabled).length;
    const monthlyPlan = db.subscriptionPlans.find((p) => p.billingPeriod === "monthly");
    const estimatedMrr = premiumUsers * (monthlyPlan?.priceAmount ?? 299);

    return NextResponse.json({
      dataMode: isSupabaseConfigured() ? "supabase" : "local_demo_store",
      kpis: {
        totalUsers,
        activeUsers,
        newRegistrations30d: db.users.length,
        dauEstimate: Math.max(1, Math.round(activeUsers * 0.67)),
        mauEstimate: activeUsers,
        totalWorkoutsCompleted: totalCompletedWorkouts,
        publishedExercises: db.exercises.filter((e) => e.isPublished).length,
        verifiedAnimations,
        totalAnimations: db.mediaAssets.length,
        publishedPrograms: db.programs.filter((p) => p.isPublished).length,
        indianFoodsCount: db.foods.length,
        premiumUsers,
        estimatedMrrInr: estimatedMrr,
        retentionRatePct: totalUsers ? Math.round((activeUsers / totalUsers) * 100) : 0,
      },
      popularExercises: db.exercises.slice(0, 4).map((e, idx) => ({
        id: e.id,
        name: e.name,
        environment: e.environment,
        demoSessionsCount: 120 - idx * 22,
      })),
      recentAuditLogs: db.auditLogs.slice(0, 6),
    });
  });
}
