// Supabase Edge Function: GDPR / Privacy Data Export & Account Deletion
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
  const authHeader = req.headers.get("Authorization");

  if (!authHeader) {
    return new Response(JSON.stringify({ error: "Unauthorized" }), {
      status: 401,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey);
  const userClient = createClient(supabaseUrl, Deno.env.get("SUPABASE_ANON_KEY") ?? "", {
    global: { headers: { Authorization: authHeader } },
  });

  const { data: { user } } = await userClient.auth.getUser();
  if (!user) {
    return new Response(JSON.stringify({ error: "Invalid user session" }), {
      status: 401,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  const { action } = await req.json();

  if (action === "export") {
    const [profile, assessments, sessions, meals, weights, steps, consents] = await Promise.all([
      adminClient.from("user_profiles").select("*").eq("id", user.id).single(),
      adminClient.from("user_fitness_assessments").select("*").eq("user_id", user.id),
      adminClient.from("workout_sessions").select("*").eq("user_id", user.id),
      adminClient.from("meals").select("*, meal_items(*)").eq("user_id", user.id),
      adminClient.from("weight_logs").select("*").eq("user_id", user.id),
      adminClient.from("step_logs").select("*").eq("user_id", user.id),
      adminClient.from("user_health_consents").select("*").eq("user_id", user.id),
    ]);

    return new Response(
      JSON.stringify({
        exported_at: new Date().toISOString(),
        profile: profile.data,
        assessments: assessments.data ?? [],
        workout_sessions: sessions.data ?? [],
        meals: meals.data ?? [],
        weight_logs: weights.data ?? [],
        step_logs: steps.data ?? [],
        consents: consents.data ?? [],
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }

  if (action === "delete") {
    const { error } = await adminClient.auth.admin.deleteUser(user.id);
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }
    return new Response(JSON.stringify({ deleted: true }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  return new Response(JSON.stringify({ error: "Unsupported action" }), {
    status: 400,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
});
