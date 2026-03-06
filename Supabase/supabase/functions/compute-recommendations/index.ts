import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

/**
 * Recommendation Engine — Phase 1: Keyword Scoring
 *
 * score(song, chapter) =
 *   0.50 * keyword_overlap_score
 * + 0.30 * theme_match_score
 * + 0.10 * genre_relevance_score
 * + 0.10 * community_signal_score
 */

const WEIGHTS = {
  keyword: 0.5,
  theme: 0.3,
  genre: 0.1,
  community: 0.1,
};

const WORSHIP_GENRES = new Set([
  "worship", "gospel", "christian", "ccm", "christian rock", "christian hip hop",
]);
const PARTIAL_GENRES = new Set([
  "folk", "acoustic", "soul", "r&b", "classical", "ambient",
]);

function computeOverlap(a: string[], b: string[]): number {
  if (!b.length) return 0;
  const setA = new Set(a.map((s) => s.toLowerCase()));
  const matches = b.filter((w) => setA.has(w.toLowerCase()));
  return matches.length / b.length;
}

function genreScore(genres: string[]): number {
  for (const g of genres) {
    const lower = g.toLowerCase();
    if (WORSHIP_GENRES.has(lower)) return 1.0;
    if (PARTIAL_GENRES.has(lower)) return 0.5;
  }
  return 0.2;
}

interface Song {
  id: string;
  keywords: string[];
  genres: string[];
}

interface Chapter {
  chapter_id: number;
  keywords: string[];
  themes: string[];
}

serve(async (req) => {
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);

    const body = await req.json().catch(() => ({}));
    const targetSongId: string | undefined = body.song_id;

    // Fetch songs
    let songsQuery = supabase.from("songs").select("id, keywords, genres");
    if (targetSongId) {
      songsQuery = songsQuery.eq("id", targetSongId);
    }
    const { data: songs, error: songsError } = await songsQuery;
    if (songsError) throw songsError;

    // Fetch passage themes
    const { data: chapters, error: chaptersError } = await supabase
      .from("passage_themes")
      .select("chapter_id, keywords, themes");
    if (chaptersError) throw chaptersError;

    // Fetch community signal: count of links per chapter
    const { data: linkCounts } = await supabase.rpc("get_chapter_link_counts");
    const maxLinks = Math.max(...(linkCounts?.map((r: any) => r.count) || [1]), 1);

    const linkCountMap = new Map<string, number>();
    for (const row of linkCounts || []) {
      linkCountMap.set(`${row.song_id}_${row.chapter_id}`, row.count);
    }

    // Compute scores
    const scores: Array<{
      song_id: string;
      chapter_id: number;
      score: number;
      match_reasons: object;
    }> = [];

    for (const song of (songs as Song[]) || []) {
      for (const chapter of (chapters as Chapter[]) || []) {
        const keywordScore = computeOverlap(song.keywords || [], chapter.keywords || []);
        const themeScore = computeOverlap(song.keywords || [], chapter.themes || []);
        const genreScoreVal = genreScore(song.genres || []);

        const communityKey = `${song.id}_${chapter.chapter_id}`;
        const communityCount = linkCountMap.get(communityKey) || 0;
        const communitySignal = Math.log(1 + communityCount) / Math.log(1 + maxLinks);

        const totalScore =
          WEIGHTS.keyword * keywordScore +
          WEIGHTS.theme * themeScore +
          WEIGHTS.genre * genreScoreVal +
          WEIGHTS.community * communitySignal;

        // Only store if score is meaningful
        if (totalScore > 0.05) {
          const keywordMatches = (song.keywords || []).filter((k) =>
            (chapter.keywords || []).map((w) => w.toLowerCase()).includes(k.toLowerCase())
          );
          const themeMatches = (song.keywords || []).filter((k) =>
            (chapter.themes || []).map((w) => w.toLowerCase()).includes(k.toLowerCase())
          );

          scores.push({
            song_id: song.id,
            chapter_id: chapter.chapter_id,
            score: Math.round(totalScore * 1000) / 1000,
            match_reasons: {
              keyword_matches: keywordMatches,
              theme_matches: themeMatches,
              genre_boost: genreScoreVal,
              community_signal: Math.round(communitySignal * 1000) / 1000,
            },
          });
        }
      }
    }

    // Upsert scores in batches
    const BATCH_SIZE = 500;
    for (let i = 0; i < scores.length; i += BATCH_SIZE) {
      const batch = scores.slice(i, i + BATCH_SIZE);
      const { error } = await supabase
        .from("recommendation_scores")
        .upsert(
          batch.map((s) => ({
            ...s,
            computed_at: new Date().toISOString(),
          })),
          { onConflict: "song_id,chapter_id" }
        );
      if (error) throw error;
    }

    return new Response(
      JSON.stringify({
        computed_count: scores.length,
        songs_processed: (songs || []).length,
        chapters_processed: (chapters || []).length,
      }),
      { status: 200, headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: "Recommendation computation failed", details: String(error) }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});
