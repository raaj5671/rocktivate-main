// Supabase Edge Function: mood-voice
//
// POST { "mood": one of MOODS below }
// -> 200 { text, verse, advice, reference, audio: <base64 mp3> }
//
// Each call picks one of Jesus' own words for the mood from the Gospels
// (World English Bible, public domain), then Claude writes fresh advice from
// Jesus based on that verse. The verse and advice are spoken together, about
// 20 to 30 seconds, in the ElevenLabs "Bill" voice.
//
// The API keys live only in this function's secrets:
//   supabase secrets set ANTHROPIC_API_KEY=... ELEVENLABS_API_KEY=...

import Anthropic from "npm:@anthropic-ai/sdk@1.8.0";

const ELEVENLABS_VOICE_ID = "pqHfZKP75CvOlQylNhV4"; // "Bill"
const MOODS = [
  "Joyful",
  "Hopeful",
  "Peaceful",
  "Grateful",
  "Sad",
  "Grieving",
  "Lonely",
  "Disappointed",
  "Depressed",
  "Anxious",
  "Weary",
] as const;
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
  Sad: [
    {
      text: "Blessed are those who mourn, for they shall be comforted.",
      reference: "Matthew 5:4",
    },
    {
      text: "You will be sorrowful, but your sorrow will be turned into joy.",
      reference: "John 16:20",
    },
    {
      text: "Come to me, all you who labor and are heavily burdened, and I will give you rest.",
      reference: "Matthew 11:28",
    },
  ],
  Grieving: [
    {
      text: "Blessed are those who mourn, for they shall be comforted.",
      reference: "Matthew 5:4",
    },
    {
      text: "I am the resurrection and the life. He who believes in me will still live, even if he dies.",
      reference: "John 11:25",
    },
    {
      text: "In my Father's house are many homes. If it weren't so, I would have told you. I am going to prepare a place for you.",
      reference: "John 14:2",
    },
    {
      text: "I will see you again, and your heart will rejoice, and no one will take your joy away from you.",
      reference: "John 16:22",
    },
  ],
  Lonely: [
    {
      text: "I will not leave you orphans. I will come to you.",
      reference: "John 14:18",
    },
    {
      text: "Behold, I am with you always, even to the end of the age.",
      reference: "Matthew 28:20",
    },
    {
      text: "I am the good shepherd. I know my own, and I'm known by my own.",
      reference: "John 10:14",
    },
  ],
  Disappointed: [
    {
      text: "You don't know what I am doing now, but you will understand later.",
      reference: "John 13:7",
    },
    {
      text: "With men this is impossible, but with God all things are possible.",
      reference: "Matthew 19:26",
    },
    {
      text: "Put out into the deep, and let down your nets for a catch.",
      reference: "Luke 5:4",
    },
    {
      text: "If you can believe, all things are possible to him who believes.",
      reference: "Mark 9:23",
    },
  ],
  Depressed: [
    {
      text: "Come to me, all you who labor and are heavily burdened, and I will give you rest.",
      reference: "Matthew 11:28",
    },
    {
      text: "He who comes to me I will in no way throw out.",
      reference: "John 6:37",
    },
    {
      text: "I am the light of the world. He who follows me will not walk in the darkness, but will have the light of life.",
      reference: "John 8:12",
    },
  ],
  Anxious: [
    {
      text: "Therefore don't be anxious for tomorrow, for tomorrow will be anxious for itself.",
      reference: "Matthew 6:34",
    },
    {
      text: "Don't let your heart be troubled. Believe in God. Believe also in me.",
      reference: "John 14:1",
    },
    {
      text: "The very hairs of your head are all counted. Therefore don't be afraid. You are of more value than many sparrows.",
      reference: "Luke 12:7",
    },
  ],
  Weary: [
    {
      text: "Come to me, all you who labor and are heavily burdened, and I will give you rest. Take my yoke upon you and learn from me, for I am gentle and lowly in heart; and you will find rest for your souls.",
      reference: "Matthew 11:28-29",
    },
    {
      text: "You come apart into a deserted place, and rest awhile.",
      reference: "Mark 6:31",
    },
    {
      text: "For my yoke is easy, and my burden is light.",
      reference: "Matthew 11:30",
    },
  ],
};

const SYSTEM_PROMPT = `You write short spoken messages for a Christian devotional app. \
The listener chose how they feel today. A verse of Jesus' own words is read to them \
first, and your words follow straight after it, spoken in Jesus' voice as advice \
from him directly to them.

Speak in the first person as Jesus, warmly and personally, the way he speaks in \
the Gospels: tender, unhurried, never preachy. Build your words on the verse: \
draw out what it means for someone who feels this way today, and give them one \
or two simple, practical things to hold on to or do. Do not repeat the verse, \
do not quote other scripture verbatim, and do not mention chapter or verse. Do \
not invent new doctrine, prophecies or promises the Gospels do not make.

When the listener is sad, grieving, lonely, disappointed, depressed, anxious or \
weary, meet them in it: do not tell them to cheer up, do not promise the feeling \
will vanish, and never suggest it comes from a lack of faith. When they are \
grieving, honour the one they miss and their love for them. When they feel \
depressed, gently encourage them to let someone they trust walk with them too.

Begin with "My child," and end on a sentence of comfort or blessing. Because it \
is converted to speech, use only plain sentences with commas and periods: no \
quotation marks, dashes, lists, emoji or headings. Reply with the message only.`;

const anthropic = new Anthropic({ apiKey: Deno.env.get("ANTHROPIC_API_KEY") });

// Verse plus advice should last 20 to 30 seconds when spoken at Bill's slow
// pace (about 130 words a minute), so about 70 words in all.
const TOTAL_WORDS = 70;

function pick<T>(items: T[]): T {
  return items[Math.floor(Math.random() * items.length)];
}

function wordCount(text: string): number {
  return text.trim().split(/\s+/).length;
}

async function writeAdvice(
  mood: Mood,
  verse: { text: string; reference: string },
): Promise<string | null> {
  const target = Math.min(60, Math.max(40, TOTAL_WORDS - wordCount(verse.text)));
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
        content:
          `The listener feels ${mood.toLowerCase()} today.\n\n` +
          `The verse read to them first (${verse.reference}): ${verse.text}\n\n` +
          `Write what you say next, about ${target} words.`,
      }],
    });
    if (response.stop_reason === "refusal") return null;
    const text = response.content
      .flatMap((block) => (block.type === "text" ? [block.text] : []))
      .join(" ")
      .trim();
    return text || null;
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

  // A verse, then Jesus' advice on it, written fresh every time.
  const verse = pick(VERSES[m]);
  const advice = await writeAdvice(m, verse);
  if (!advice) return json({ error: "Message generation failed" }, 502);
  const text = `${verse.text} ${advice}`;

  try {
    const audio = await speak(text);
    return json({ text, verse: verse.text, advice, reference: verse.reference, audio: toBase64(audio) });
  } catch (error) {
    console.error(error);
    return json({ error: "Voice generation failed" }, 502);
  }
});
