-- Fixes an existing "VerseHighlights" table created from the original
-- verse_highlights.sql: the "color" column was "integer" (signed 32-bit),
-- but Flutter's Color.value is an unsigned 32-bit ARGB int, so every
-- opaque highlight color (alpha 0xFF, e.g. 4293892762) overflowed it and
-- the write silently failed. Run this once if you already ran the
-- original migration.

alter table public."VerseHighlights"
  alter column color type bigint;
