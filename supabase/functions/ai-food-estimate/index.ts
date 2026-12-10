// Supabase Edge Function: AI Food Photo Nutrition Estimator
// Always flags values as estimates requiring user confirmation.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  const llmApiKey = Deno.env.get("LLM_API_KEY") ?? "";
  if (!llmApiKey) {
    return new Response(
      JSON.stringify({
        configured: false,
        is_estimated: true,
        disclaimer:
          "AI Vision Food Analysis requires a server-side LLM_API_KEY. Please search our verified Indian Food Database or enter values manually.",
        items: [],
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }

  const { imageBase64, mimeType = "image/jpeg" } = await req.json();
  if (!imageBase64) {
    return new Response(JSON.stringify({ error: "imageBase64 is required" }), {
      status: 400,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  const resp = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${llmApiKey}`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        contents: [
          {
            role: "user",
            parts: [
              {
                text: "Identify food items in this photo (prioritizing Indian dishes if present) and return ONLY JSON array of {name, estimated_serving_label, calories_kcal, protein_g, carbs_g, fat_g}.",
              },
              { inline_data: { mime_type: mimeType, data: imageBase64 } },
            ],
          },
        ],
      }),
    }
  );

  const data = await resp.json();
  return new Response(
    JSON.stringify({
      configured: true,
      is_estimated: true,
      disclaimer: "All macro and calorie figures are visual estimates. Please edit and confirm before logging.",
      raw: data?.candidates?.[0]?.content?.parts?.[0]?.text ?? "[]",
    }),
    { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
  );
});
