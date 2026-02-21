import Foundation

/// A user-created link between a song and a Bible passage.
struct PassageSongLink: Codable, Identifiable, Sendable {
    let id: String
    let userId: String
    let songId: String
    let passageStartVerseId: Int
    let passageEndVerseId: Int
    let note: String?
    let upvoteCount: Int
    let createdAt: Date?

    /// Expanded song data (populated via Supabase join).
    var song: Song?
}
