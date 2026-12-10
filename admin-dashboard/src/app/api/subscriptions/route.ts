import crypto from "crypto";
import { NextResponse } from "next/server";
import { z } from "zod";
import { withPermission } from "@/lib/auth/api-helper";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";

const PlanPatchSchema = z.object({
  type: z.literal("plan"),
  id: z.string().min(1),
  name: z.string().min(2).optional(),
  priceAmount: z.coerce.number().min(0).optional(),
  currency: z.string().min(3).max(3).optional(),
  features: z.array(z.string()).optional(),
  isActive: z.boolean().optional(),
});

const CouponCreateSchema = z.object({
  type: z.literal("coupon"),
  code: z.string().min(3).toUpperCase(),
  discountPercent: z.coerce.number().int().min(1).max(100),
  maxRedemptions: z.coerce.number().int().min(1).default(100),
});

export async function GET() {
  return withPermission("analytics.read", async () => {
    const db = readAdminStore();
    return NextResponse.json({
      plans: db.subscriptionPlans,
      coupons: db.coupons,
    });
  });
}

export async function POST(request: Request) {
  return withPermission("billing.write", async (session) => {
    const data = CouponCreateSchema.parse(await request.json());
    const id = `cpn-${crypto.randomUUID().slice(0, 8)}`;
    const coupon = mutateAdminStore(
      (state) => {
        const nextCoupon = {
          id,
          code: data.code,
          discountPercent: data.discountPercent,
          maxRedemptions: data.maxRedemptions,
          redeemedCount: 0,
          isActive: true,
        };
        return {
          nextState: { ...state, coupons: [nextCoupon, ...state.coupons] },
          result: nextCoupon,
        };
      },
      {
        adminEmail: session.email,
        action: "COUPON_CREATED",
        entityType: "coupon",
        entityId: id,
        details: `Created coupon ${data.code} (${data.discountPercent}% off)`,
      }
    );
    return NextResponse.json({ coupon }, { status: 201 });
  });
}

export async function PATCH(request: Request) {
  return withPermission("billing.write", async (session) => {
    const data = PlanPatchSchema.parse(await request.json());
    const plan = mutateAdminStore(
      (state) => {
        const idx = state.subscriptionPlans.findIndex((p) => p.id === data.id);
        if (idx === -1) throw new Error("Plan not found");
        const { type: _t, id: _id, ...updates } = data;
        const nextPlan = { ...state.subscriptionPlans[idx], ...updates };
        const plans = [...state.subscriptionPlans];
        plans[idx] = nextPlan;
        return { nextState: { ...state, subscriptionPlans: plans }, result: nextPlan };
      },
      {
        adminEmail: session.email,
        action: "SUBSCRIPTION_PLAN_UPDATED",
        entityType: "subscription_plan",
        entityId: data.id,
        details: JSON.stringify(data),
      }
    );
    return NextResponse.json({ plan });
  });
}
