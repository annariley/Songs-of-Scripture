-- Migration 004: Make verse FKs nullable on passage_song_links
-- The verse IDs come from bible-api.com, not our DB, so FK constraint fails.
-- Link songs to chapters (which exist in our DB) with optional verse range.

-- Drop existing foreign key constraints on verse columns
ALTER TABLE public.passage_song_links
  DROP CONSTRAINT IF EXISTS passage_song_links_passage_start_verse_id_fkey;

ALTER TABLE public.passage_song_links
  DROP CONSTRAINT IF EXISTS passage_song_links_passage_end_verse_id_fkey;

-- Add chapter_id column for reliable linking
ALTER TABLE public.passage_song_links
  ADD COLUMN IF NOT EXISTS chapter_id INTEGER REFERENCES public.bible_chapters(id);

-- Make verse columns nullable (optional precision)
ALTER TABLE public.passage_song_links
  ALTER COLUMN passage_start_verse_id DROP NOT NULL;

ALTER TABLE public.passage_song_links
  ALTER COLUMN passage_end_verse_id DROP NOT NULL;

-- Index for chapter-based queries
CREATE INDEX IF NOT EXISTS idx_passage_song_links_chapter_id
  ON public.passage_song_links(chapter_id);
