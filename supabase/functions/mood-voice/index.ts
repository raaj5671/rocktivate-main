// Supabase Edge Function: mood-voice
//
// POST { "mood": "Joyful" | "Hopeful" | "Peaceful" | "Grateful" }
// -> 200 { text, source: "message" | "verse", reference, audio: <base64 mp3> }
//
// Each call returns something new for the mood: either a fresh, gentle
// first-person message written by Claude, or one of Jesus' own words from the
// Gospels (World English Bible, public domain), spoken in the ElevenLabs
// "Bill" voice. The API keys live only in this function's secrets:
//   supabase secrets set ANTHROPIC_API_KEY=... ELEVENLABS_API_KEY=...

import Anthropic from "npm:@anthropic-ai/sdk@1.8.0";

const ELEVENLABS_VOICE_ID = "pqHfZKP75CvOlQylNhV4"; // "Bill"
const MOODS = ["Joyful", "Hopeful", "Peaceful", "Grateful"] as const;
type Mood = (typeof MOODS)[number];

// Jesus' words, World English Bible (public domain).
const VERSES: Record<Mood, { text: string; reference: string }[]> = {
  Joyful: [
    {
      text: "I have spoken these things to you, that my joy may remain in you, and that your joy may be made full.",
      reference: "John 15:11",
    },
    {
      text: "I will see you again, and your heart will rejoice, and no one will take your joy away from you.",
      reference: "John 16:22",
    },
    {
      text: "I came that they may have life, and may have it abundantly.",
      reference: "John 10:10",
    },
    {
      text: "Even as the Father has loved me, I also have loved you. Remain in my love.",
      reference: "John 15:9",
    },
  ],
  Hopeful: [
    {
      text: "I have told you these things, that in me you may have peace. In the world you have trouble; but cheer up! I have overcome the world.",
      reference: "John 16:33",
    },
    {
      text: "Behold, I am with you always, even to the end of the age.",
      reference: "Matthew 28:20",
    },
    {
      text: "Ask, and it will be given you. Seek, and you will find. Knock, and it will be opened for you.",
      reference: "Matthew 7:7",
    },
    {
      text: "I am the light of the world. He who follows me will not walk in the darkness, but will have the light of life.",
      reference: "John 8:12",
    },
  ],
  Peaceful: [
    {
      text: "Peace I leave with you. My peace I give to you; not as the world gives, I give to you. Don't let your heart be troubled, neither let it be fearful.",
      reference: "John 14:27",
    },
    {
      text: "Come to me, all you who labor and are heavily burdened, and I will give you rest. Take my yoke upon you and learn from me, for I am gentle and lowly in heart; and you will find rest for your souls.",
      reference: "Matthew 11:28-29",
    },
    {
      text: "Don't let your heart be troubled. Believe in God. Believe also in me.",
      reference: "John 14:1",
    },
  ],
  Grateful: [
    {
      text: "See the birds of the sky, that they don't sow, neither do they reap, nor gather into barns. Your heavenly Father feeds them. Aren't you of much more value than they?",
      reference: "Matthew 6:26",
    },
    {
      text: "Don't be afraid, little flock, for it is your Father's good pleasure to give you the Kingdom.",
      reference: "Luke 12:32",
    },
    {
      text: "Your Father knows what things you need, before you ask him.",
      reference: "Matthew 6:8",
    },
  ],
};

// Passages Claude may draw on, so successive messages vary in theme.
const INSPIRATIONS: Record<Mood, string[]> = {
  Joyful: ["John 15:11", "John 16:22", "Luke 15:7", "John 10:10", "Luke 10:20"],
  Hopeful: ["John 16:33", "Revelation 21:5", "Matthew 28:20", "John 14:2-3", "Mark 9:23"],
  Peaceful: ["John 14:27", "Matthew 11:28-29", "Mark 4:39", "Matthew 6:34", "Luke 10:41-42"],
  Grateful: ["Luke 17:15-19", "Matthew 6:26", "John 6:11", "Matthew 6:8", "Luke 12:27"],
};

const SYSTEM_PROMPT = `You write short spoken messages for a Christian devotional app. \
The listener chose how they feel today, and the message is read aloud in Jesus' \
voice, speaking warmly and personally to them.

Write in the first person as Jesus, gently and simply, the way he speaks in the \
Gospels: tender, unhurried, never preachy. Ground the message in the passage \
you are given, but put it in your own words; do not quote scripture verbatim and \
do not mention chapter or verse. Do not invent new doctrine, prophecies or \
promises the Gospels do not make.

The message is about 50 to 60 words, roughly 20 seconds when spoken slowly. \
It begins with "My child," and ends on a sentence of comfort or blessing. \
Because it is converted to speech, use only plain sentences with commas and \
periods: no quotation marks, dashes, lists, emoji or headings. \
Reply with the message only.`;

const anthropic = new Anthropic({ apiKey: Deno.env.get("ANTHROPIC_API_KEY") });

function pick<T>(items: T[]): T {
  return items[Math.floor(Math.random() * items.length)];
}

async function writeMessage(mood: Mood): Promise<{ text: string; reference: string } | null> {
  const passage = pick(INSPIRATIONS[mood]);
  try {
    const response = await anthropic.beta.messages.create({
      model: "claude-opus-5-5",
      max_tokens: 2000,
      // A short creative message: low effort keeps it quick for a tap-to-play button.
      output_config: { effort: "low" },
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      system: SYSTEM_PROMPT,
      messages: [{
        role: "user",
        content: `The listener feels ${mood.toLowerCase()} today. Draw on ${passage}.`,
      }],
    });
    if (response.stop_reason === "refusal") return null;
    const text = response.content
      .flatMap((block) => (block.type === "text" ? [block.text] : []))
      .join(" ")
      .trim();
    return text ? { text, reference: passage } : null;
  } catch (error) {
    if (error instanceof Anthropic.RateLimitError) {
      console.error("Claude rate limited");
    } else if (error instanceof Anthropic.APIError) {
      console.error(`Claude API error ${error.status}: ${error.message}`);
    } else {
      console.error("Claude request failed", error);
    }
    return null;
  }
}

async function speak(text: string): Promise<Uint8Array> {
  const res = await fetch(
    `https://api.elevenlabs.io/v1/text-to-speech/${ELEVENLABS_VOICE_ID}?output_format=mp3_44100_128`,
    {
      method: "POST",
      headers: {
        "xi-api-key": Deno.env.get("ELEVENLABS_API_KEY") ?? "",
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        text,
        model_id: "eleven_multilingual_v2",
        voice_settings: { stability: 0.6, similarity_boost: 0.75, style: 0.2, speed: 0.9 },
      }),
    },
  );
  if (!res.ok) {
    throw new Error(`ElevenLabs ${res.status}: ${(await res.text()).slice(0, 200)}`);
  }
  return new Uint8Array(await res.arrayBuffer());
}

function toBase64(bytes: Uint8Array): string {
  let binary = "";
  const chunk = 0x8000;
  for (let i = 0; i < bytes.length; i += chunk) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunk));
  }
  return btoa(binary);
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  let mood: string | undefined;
  try {
    mood = (await req.json())?.mood;
  } catch {
    return json({ error: "Body must be JSON: { mood }" }, 400);
  }
  if (!MOODS.includes(mood as Mood)) {
    return json({ error: `mood must be one of ${MOODS.join(", ")}` }, 400);
  }
  const m = mood as Mood;

  // Half the time a verse, half the time a fresh message; a failed message
  // falls back to a verse so the button always says something.
  let source: "message" | "verse" = Math.random() < 0.5 ? "message" : "verse";
  let content = source === "message" ? await writeMessage(m) : null;
  if (!content) {
    source = "verse";
    content = pick(VERSES[m]);
  }

  try {
    const audio = await speak(content.text);
    return json({ text: content.text, source, reference: content.reference, audio: toBase64(audio) });
  } catch (error) {
    console.error(error);
    return json({ error: "Voice generation failed" }, 502);
  }
});
