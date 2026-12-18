// Supabase Edge Function: ask-ai
//
// POST { "messages": [{ "role": "user" | "assistant", "content": string }, ...] }
// Authorization: Bearer <signed-in user's access token>
// -> 200 { content: [{ type: "text", text }] }
//
// The app's Ask AI chat and AI answers. Claude is called from here so the API
// key never ships inside the app; only signed-in users can use it. The reply
// keeps the shape of Claude's own response, so the app reads it unchanged.
//
// Secrets: ANTHROPIC_API_KEY (set with `supabase secrets set`). SUPABASE_URL
// and SUPABASE_ANON_KEY are provided by Supabase.

import Anthropic from "npm:@anthropic-ai/sdk@1.8.0";
import { createClient } from "npm:@supabase/supabase-js@2";

// The model and prompt the app used when it called Claude directly.
const MODEL = "claude-haiku-4-5";
const MAX_TOKENS = 1024;
const SYSTEM_PROMPT =
  "You are a helpful assistant. You must always respond as a Bible scholar " +
  "with helpful, biblically correct and theologically correct information.";

// Limits on what one request may send, so the endpoint can't be used for
// arbitrarily large prompts.
const MAX_TURNS = 40;
const MAX_TURN_CHARS = 8000;
const MAX_TOTAL_CHARS = 60000;

type Turn = { role: "user" | "assistant"; content: string };

const anthropic = new Anthropic({ apiKey: Deno.env.get("ANTHROPIC_API_KEY") });

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

/** The conversation if it is well formed, otherwise an error message. */
function parseMessages(value: unknown): Turn[] | string {
  if (!Array.isArray(value) || value.length === 0) {
    return "messages must be a non-empty array";
  }
  if (value.length > MAX_TURNS) return `at most ${MAX_TURNS} messages`;
  let total = 0;
  const turns: Turn[] = [];
  for (const [i, turn] of value.entries()) {
    const role = turn?.role;
    const content = turn?.content;
    if (role !== "user" && role !== "assistant") {
      return `messages[${i}].role must be user or assistant`;
    }
    if (typeof content !== "string" || content.trim() === "") {
      return `messages[${i}].content must be non-empty text`;
    }
    if (content.length > MAX_TURN_CHARS) {
      return `messages[${i}] is longer than ${MAX_TURN_CHARS} characters`;
    }
    total += content.length;
    turns.push({ role, content });
  }
  if (total > MAX_TOTAL_CHARS) return "conversation is too long";
  if (turns[0].role !== "user" || turns[turns.length - 1].role !== "user") {
    return "conversation must start and end with a user message";
  }
  return turns;
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  // Signed-in users only.
  const token = req.headers.get("Authorization")?.replace(/^Bearer\s+/i, "");
  if (!token) return json({ error: "Sign in required" }, 401);
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_ANON_KEY") ?? "",
  );
  const { data: userData, error: authError } = await supabase.auth.getUser(token);
  if (authError || !userData?.user) return json({ error: "Sign in required" }, 401);

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return json({ error: "Body must be JSON: { messages }" }, 400);
  }
  const messages = parseMessages((body as { messages?: unknown })?.messages);
  if (typeof messages === "string") return json({ error: messages }, 400);

  try {
    const response = await anthropic.messages.create({
      model: MODEL,
      max_tokens: MAX_TOKENS,
      system: SYSTEM_PROMPT,
      messages,
    });
    const text = response.content
      .flatMap((block) => (block.type === "text" ? [block.text] : []))
      .join("\n")
      .trim();
    if (!text) return json({ error: "No answer was returned" }, 502);
    return json({ content: [{ type: "text", text }] });
  } catch (error) {
    if (error instanceof Anthropic.RateLimitError) {
      console.error("Claude rate limited");
      return json({ error: "Too many requests, try again shortly" }, 429);
    }
    if (error instanceof Anthropic.APIError) {
      console.error(`Claude API error ${error.status}: ${error.message}`);
    } else {
      console.error("Claude request failed", error);
    }
    return json({ error: "Answer generation failed" }, 502);
  }
});
