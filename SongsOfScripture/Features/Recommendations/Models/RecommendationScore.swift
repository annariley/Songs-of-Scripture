import Foundation

/// A pre-computed recommendation score linking a song to a chapter.
struct RecommendationScore: Codable, Identifiable, Sendable {
    let id: String
    let songId: String
    let chapterId: Int
    let score: Float
    let matchReasons: MatchReasons?
    let computedAt: Date?

    /// Expanded song data (populated via Supabase join).
    var song: Song?
}

/// Explains why a song was recommended for a passage.
struct MatchReasons: Codable, Sendable {
    let keywordMatches: [String]?
    let themeMatches: [String]?
    let genreBoost: Float?
    let communitySignal: Float?

    /// Human-readable summary of match reasons.
    var summary: String {
        var parts: [String] = []
        if let keywords = keywordMatches, !keywords.isEmpty {
            parts.append("Keywords: \(keywords.joined(separator: ", "))")
        }
        if let themes = themeMatches, !themes.isEmpty {
            parts.append("Themes: \(themes.joined(separator: ", "))")
        }
        return parts.isEmpty ? "Recommended for you" : parts.joined(separator: " • ")
    }
}
