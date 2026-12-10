// Supabase Edge Function: AI Personal Fitness Coach
// Enforces user auth, AI consent, tier daily usage limits, and medical/nutrition safety guardrails.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const llmApiKey = Deno.env.get("LLM_API_KEY") ?? "";

    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing authorization header" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const userClient = createClient(supabaseUrl, Deno.env.get("SUPABASE_ANON_KEY") ?? "", {
      global: { headers: { Authorization: authHeader } },
    });

    const { data: { user }, error: authErr } = await userClient.auth.getUser();
    if (authErr || !user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { message, conversationId, includeUserContext = true } = await req.json();
    if (!message || typeof message !== "string" || message.trim().length === 0) {
      return new Response(JSON.stringify({ error: "Message is required" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: settings } = await adminClient.from("ai_settings").select("*").limit(1).single();
    if (settings && !settings.is_coach_enabled) {
      return new Response(JSON.stringify({ error: "AI Coach is currently disabled by administrator." }), {
        status: 503,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: profile } = await adminClient
      .from("user_profiles")
      .select("subscription_tier, preferred_language")
      .eq("id", user.id)
      .single();

    const dailyLimit =
      profile?.subscription_tier === "premium"
        ? settings?.daily_premium_limit ?? 60
        : settings?.daily_free_limit ?? 5;

    const todayStart = new Date();
    todayStart.setUTCHours(0, 0, 0, 0);
    const { count: usedToday } = await adminClient
      .from("ai_usage_logs")
      .select("*", { count: "exact", head: true })
      .eq("user_id", user.id)
      .eq("feature", "coach_chat")
      .gte("created_at", todayStart.toISOString());

    if ((usedToday ?? 0) >= dailyLimit) {
      return new Response(
        JSON.stringify({ error: `Daily AI Coach limit (${dailyLimit}) reached for your current plan.` }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Check explicit AI personalization consent before reading fitness assessment
    let contextSummary = "User context omitted (consent not granted or disabled).";
    if (includeUserContext) {
      const { data: consent } = await adminClient
        .from("user_health_consents")
        .select("granted")
        .eq("user_id", user.id)
        .eq("consent_type", "ai_personalization")
        .order("granted_at", { ascending: false })
        .limit(1)
        .maybeSingle();

      if (consent?.granted) {
        const { data: assessment } = await adminClient
          .from("user_fitness_assessments")
          .select("fitness_level, primary_goal, preferred_location, available_equipment, injury_limitations")
          .eq("user_id", user.id)
          .eq("is_current", true)
          .maybeSingle();
        if (assessment) {
          contextSummary = JSON.stringify(assessment);
        }
      }
    }

    // Honest behavior when external LLM API key is not configured
    if (!llmApiKey) {
      return new Response(
        JSON.stringify({
          mode: "local_safety_fallback",
          configured: false,
          reply:
            "AI Coach external LLM API key is not configured on the server yet. General guidance: Focus on controlled form, stay hydrated, and stop immediately if you feel pain or dizziness. Consult a qualified doctor for medical questions.",
          contextUsed: contextSummary,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const systemPrompt = `${settings?.system_instructions ?? ""}\nSAFETY RULES: ${settings?.safety_instructions ?? ""}\nUser Context: ${contextSummary}`;
    const llmResponse = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${settings?.model_name ?? "gemini-2.5-flash"}:generateContent?key=${llmApiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            { role: "user", parts: [{ text: `${systemPrompt}\n\nUser Question: ${message}` }] },
          ],
        }),
      }
    );

    if (!llmResponse.ok) {
      return new Response(JSON.stringify({ error: "Upstream LLM request failed" }), {
        status: 502,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const llmJson = await llmResponse.json();
    const reply =
      llmJson?.candidates?.[0]?.content?.parts?.[0]?.text ??
      "I could not generate a response right now. Please try again.";

    await adminClient.from("ai_usage_logs").insert({
      user_id: user.id,
      feature: "coach_chat",
      tokens_used: llmJson?.usageMetadata?.totalTokenCount ?? 0,
      estimated_cost_usd: 0.001,
    });

    return new Response(
      JSON.stringify({ mode: "live_llm", configured: true, conversationId, reply }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
