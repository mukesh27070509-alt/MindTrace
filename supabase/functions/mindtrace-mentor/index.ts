// Supabase Edge Function: mindtrace-mentor
// Keeps private AI provider API keys strictly server-side.
// Deploy with:
//   supabase secrets set AI_API_KEY=your_key AI_MODEL=gpt-4o-mini
//   supabase functions deploy mindtrace-mentor

import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const apiKey = Deno.env.get("AI_API_KEY");
    const model = Deno.env.get("AI_MODEL") ?? "gpt-4o-mini";

    const body = await req.json();
    const prompt = String(body.prompt ?? "").trim();
    const mode = String(body.mode ?? "personalCoach");
    const userName = String(body.userName ?? "Agent");

    if (!prompt) {
      return new Response(
        JSON.stringify({ error: "Prompt is required." }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    if (!apiKey) {
      return new Response(
        JSON.stringify({
          reply:
            `Hello ${userName}. Live AI is not configured on this Edge Function yet. ` +
            `Set the AI_API_KEY secret in Supabase to enable live responses.`,
          isDemoFallback: true,
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const systemPrompt =
      mode === "missionGenerator"
        ? "You are MINDTRACE Mentor, an original human-intelligence coach. " +
          "Generate one concise, realistic training scenario with 3 clues and a reflective question."
        : "You are MINDTRACE Mentor, a calm, insightful personal development coach " +
          "focused on observation, clear thinking, social intelligence, and confident communication. " +
          "Keep responses concise, encouraging, and actionable.";

    const completionRes = await fetch(
      "https://api.openai.com/v1/chat/completions",
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${apiKey}`,
        },
        body: JSON.stringify({
          model,
          messages: [
            { role: "system", content: systemPrompt },
            { role: "user", content: prompt },
          ],
          max_tokens: 350,
          temperature: 0.7,
        }),
      },
    );

    if (!completionRes.ok) {
      return new Response(
        JSON.stringify({ error: "Upstream AI provider request failed." }),
        {
          status: 502,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const data = await completionRes.json();
    const reply =
      data?.choices?.[0]?.message?.content?.trim() ??
      "Take a calm pause and reflect on what detail matters most right now.";

    return new Response(JSON.stringify({ reply }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (_err) {
    return new Response(
      JSON.stringify({ error: "Unexpected error processing mentor request." }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});
