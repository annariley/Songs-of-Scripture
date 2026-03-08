-- Migration 003: Add write policies for songs upsert and fix link insertion
-- Run this in Supabase SQL Editor

-- Songs: allow authenticated users to UPDATE (needed for upsert/merge-duplicates)
CREATE POLICY "Auth update songs" ON public.songs
  FOR UPDATE USING (auth.role() = 'authenticated');

-- Passage song links: allow insert with server-side user_id default
-- Drop the old restrictive policy and replace with one that auto-sets user_id
DROP POLICY IF EXISTS "Users insert own links" ON public.passage_song_links;

-- Allow insert where user_id matches auth.uid() OR user_id is set by default
CREATE POLICY "Users insert own links" ON public.passage_song_links
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Set default for user_id so it auto-fills from the JWT
ALTER TABLE public.passage_song_links
  ALTER COLUMN user_id SET DEFAULT auth.uid();
