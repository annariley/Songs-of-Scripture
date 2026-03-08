-- Songs of Scripture: Migration 002 — Public read access for guest users
-- Allows unauthenticated (anon) users to read songs, links, and Bible data.
-- Run this in Supabase SQL Editor.

-- Songs: allow anon to read (song metadata is public)
CREATE POLICY "Anon read songs" ON public.songs
    FOR SELECT USING (true);

-- Passage song links: allow anon to read (community links are public)
CREATE POLICY "Anon read links" ON public.passage_song_links
    FOR SELECT USING (true);

-- Bible reference tables: allow anon to read
CREATE POLICY "Anon read bible_books" ON public.bible_books
    FOR SELECT USING (true);
CREATE POLICY "Anon read bible_chapters" ON public.bible_chapters
    FOR SELECT USING (true);
CREATE POLICY "Anon read bible_verses" ON public.bible_verses
    FOR SELECT USING (true);

-- Recommendations: allow anon to read
CREATE POLICY "Anon read recommendations" ON public.recommendation_scores
    FOR SELECT USING (true);

-- Passage themes: allow anon to read
CREATE POLICY "Anon read themes" ON public.passage_themes
    FOR SELECT USING (true);
