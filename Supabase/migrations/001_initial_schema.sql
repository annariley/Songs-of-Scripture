-- Songs of Scripture: Initial Database Migration
-- Run this in Supabase SQL Editor or as a migration.

-- ============================================================
-- USERS
-- ============================================================
CREATE TABLE IF NOT EXISTS public.users (
    id              UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    spotify_user_id TEXT UNIQUE,
    display_name    TEXT,
    avatar_url      TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_users_spotify_user_id ON public.users(spotify_user_id);

-- Secure server-side storage for Spotify refresh tokens (never exposed to client)
CREATE TABLE IF NOT EXISTS public.user_spotify_tokens (
    user_id         UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
    refresh_token   TEXT NOT NULL,
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- BIBLE REFERENCE TABLES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.bible_books (
    id              SERIAL PRIMARY KEY,
    name            TEXT NOT NULL UNIQUE,
    abbreviation    TEXT NOT NULL UNIQUE,
    testament       TEXT NOT NULL CHECK (testament IN ('OT', 'NT')),
    book_order      SMALLINT NOT NULL UNIQUE,
    chapter_count   SMALLINT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_bible_books_order ON public.bible_books(book_order);

CREATE TABLE IF NOT EXISTS public.bible_chapters (
    id              SERIAL PRIMARY KEY,
    book_id         INTEGER NOT NULL REFERENCES public.bible_books(id),
    chapter_number  SMALLINT NOT NULL,
    verse_count     SMALLINT NOT NULL DEFAULT 0,
    UNIQUE(book_id, chapter_number)
);
CREATE INDEX IF NOT EXISTS idx_bible_chapters_book ON public.bible_chapters(book_id);

CREATE TABLE IF NOT EXISTS public.bible_verses (
    id              SERIAL PRIMARY KEY,
    chapter_id      INTEGER NOT NULL REFERENCES public.bible_chapters(id),
    verse_number    SMALLINT NOT NULL,
    UNIQUE(chapter_id, verse_number)
);
CREATE INDEX IF NOT EXISTS idx_bible_verses_chapter ON public.bible_verses(chapter_id);

-- ============================================================
-- SONGS
-- ============================================================
CREATE TABLE IF NOT EXISTS public.songs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    spotify_track_id TEXT NOT NULL UNIQUE,
    title           TEXT NOT NULL,
    artist_name     TEXT NOT NULL,
    album_name      TEXT,
    album_art_url   TEXT,
    duration_ms     INTEGER,
    preview_url     TEXT,
    genres          TEXT[],
    keywords        TEXT[],
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_songs_spotify_track ON public.songs(spotify_track_id);
CREATE INDEX IF NOT EXISTS idx_songs_keywords ON public.songs USING GIN(keywords);
CREATE INDEX IF NOT EXISTS idx_songs_genres ON public.songs USING GIN(genres);

-- ============================================================
-- PASSAGE SONG LINKS
-- ============================================================
CREATE TABLE IF NOT EXISTS public.passage_song_links (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    song_id                 UUID NOT NULL REFERENCES public.songs(id) ON DELETE CASCADE,
    passage_start_verse_id  INTEGER NOT NULL REFERENCES public.bible_verses(id),
    passage_end_verse_id    INTEGER NOT NULL REFERENCES public.bible_verses(id),
    note                    TEXT,
    upvote_count            INTEGER NOT NULL DEFAULT 0,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE(user_id, song_id, passage_start_verse_id, passage_end_verse_id)
);
CREATE INDEX IF NOT EXISTS idx_psl_start_verse ON public.passage_song_links(passage_start_verse_id);
CREATE INDEX IF NOT EXISTS idx_psl_end_verse ON public.passage_song_links(passage_end_verse_id);
CREATE INDEX IF NOT EXISTS idx_psl_song ON public.passage_song_links(song_id);
CREATE INDEX IF NOT EXISTS idx_psl_user ON public.passage_song_links(user_id);

-- ============================================================
-- USER SAVED SONGS
-- ============================================================
CREATE TABLE IF NOT EXISTS public.user_saved_songs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    song_id         UUID NOT NULL REFERENCES public.songs(id) ON DELETE CASCADE,
    saved_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE(user_id, song_id)
);
CREATE INDEX IF NOT EXISTS idx_uss_user ON public.user_saved_songs(user_id);
CREATE INDEX IF NOT EXISTS idx_uss_song ON public.user_saved_songs(song_id);

-- ============================================================
-- RECOMMENDATION SCORES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.recommendation_scores (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    song_id         UUID NOT NULL REFERENCES public.songs(id) ON DELETE CASCADE,
    chapter_id      INTEGER NOT NULL REFERENCES public.bible_chapters(id),
    score           REAL NOT NULL CHECK (score >= 0 AND score <= 1),
    match_reasons   JSONB,
    computed_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE(song_id, chapter_id)
);
CREATE INDEX IF NOT EXISTS idx_rs_chapter ON public.recommendation_scores(chapter_id);
CREATE INDEX IF NOT EXISTS idx_rs_chapter_score ON public.recommendation_scores(chapter_id, score DESC);

-- ============================================================
-- PASSAGE THEMES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.passage_themes (
    id              SERIAL PRIMARY KEY,
    chapter_id      INTEGER NOT NULL REFERENCES public.bible_chapters(id),
    keywords        TEXT[] NOT NULL,
    themes          TEXT[] NOT NULL,
    UNIQUE(chapter_id)
);
CREATE INDEX IF NOT EXISTS idx_pt_chapter ON public.passage_themes(chapter_id);
CREATE INDEX IF NOT EXISTS idx_pt_keywords ON public.passage_themes USING GIN(keywords);
CREATE INDEX IF NOT EXISTS idx_pt_themes ON public.passage_themes USING GIN(themes);

-- ============================================================
-- RPC for recommendation engine
-- ============================================================
CREATE OR REPLACE FUNCTION get_chapter_link_counts()
RETURNS TABLE(song_id UUID, chapter_id INTEGER, count BIGINT) AS $$
    SELECT
        psl.song_id,
        bv.chapter_id,
        COUNT(*) as count
    FROM passage_song_links psl
    JOIN bible_verses bv ON psl.passage_start_verse_id = bv.id
    GROUP BY psl.song_id, bv.chapter_id
$$ LANGUAGE SQL STABLE;

-- ============================================================
-- ROW LEVEL SECURITY
-- ============================================================
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_spotify_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.songs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.passage_song_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_saved_songs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recommendation_scores ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bible_books ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bible_chapters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bible_verses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.passage_themes ENABLE ROW LEVEL SECURITY;

-- Users
CREATE POLICY "Users read own profile" ON public.users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users update own profile" ON public.users FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users insert own profile" ON public.users FOR INSERT WITH CHECK (auth.uid() = id);

-- Spotify tokens: NEVER readable by client (service_role only)
-- No SELECT/INSERT/UPDATE/DELETE policies = only service_role can access

-- Bible reference tables: read-only for authenticated
CREATE POLICY "Auth read bible_books" ON public.bible_books FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Auth read bible_chapters" ON public.bible_chapters FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Auth read bible_verses" ON public.bible_verses FOR SELECT USING (auth.role() = 'authenticated');

-- Songs: readable by all auth, insertable by all auth
CREATE POLICY "Auth read songs" ON public.songs FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Auth insert songs" ON public.songs FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Passage song links: public read, private write
CREATE POLICY "Auth read links" ON public.passage_song_links FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Users insert own links" ON public.passage_song_links FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users delete own links" ON public.passage_song_links FOR DELETE USING (auth.uid() = user_id);

-- User saved songs: private
CREATE POLICY "Users read own saved" ON public.user_saved_songs FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users insert own saved" ON public.user_saved_songs FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users delete own saved" ON public.user_saved_songs FOR DELETE USING (auth.uid() = user_id);

-- Recommendations: read-only for authenticated
CREATE POLICY "Auth read recommendations" ON public.recommendation_scores FOR SELECT USING (auth.role() = 'authenticated');

-- Passage themes: read-only for authenticated
CREATE POLICY "Auth read themes" ON public.passage_themes FOR SELECT USING (auth.role() = 'authenticated');
