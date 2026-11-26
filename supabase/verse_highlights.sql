-- Run this once in the Supabase SQL Editor for this project
-- (https://app.supabase.com/project/_/sql) before using the "highlight a
-- verse" feature with the new backend-synced storage. This app's anon key
-- cannot create tables itself, so this has to be applied by hand.

create table if not exists public."VerseHighlights" (
  "UUID" uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  verse_key text not null,
  bible_id text,
  version text,
  chapter_id text,
  verse_number text,
  reference text,
  verse_text text,
  -- bigint, not integer: Flutter's Color.value is an unsigned 32-bit ARGB
  -- int, and any opaque color's alpha byte (0xFF......) pushes it past
  -- Postgres's signed 32-bit "integer" range.
  color bigint,
  highlighted_at timestamptz not null default now(),
  unique (user_id, verse_key)
);

create index if not exists verse_highlights_user_id_idx
  on public."VerseHighlights" (user_id, highlighted_at desc);

alter table public."VerseHighlights" enable row level security;

create policy "Users can view their own verse highlights"
  on public."VerseHighlights" for select
  using (auth.uid() = user_id);

create policy "Users can insert their own verse highlights"
  on public."VerseHighlights" for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own verse highlights"
  on public."VerseHighlights" for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users can delete their own verse highlights"
  on public."VerseHighlights" for delete
  using (auth.uid() = user_id);
