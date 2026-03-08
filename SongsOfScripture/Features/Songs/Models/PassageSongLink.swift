import Foundation

/// A user-created link between a song and a Bible passage.
struct PassageSongLink: Codable, Identifiable, Sendable {
    let id: String?
    let userId: String?
    let songId: String
    let chapterId: Int?
    let passageStartVerseId: Int?
    let passageEndVerseId: Int?
    let note: String?
    let upvoteCount: Int?
    let createdAt: String?

    /// Expanded song data (populated via Supabase join).
    var song: Song?

    /// Custom encoding — skip nil fields so DB defaults apply.
    enum CodingKeys: String, CodingKey {
        case id, userId, songId, chapterId, passageStartVerseId, passageEndVerseId, note, upvoteCount, createdAt, song
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encodeIfPresent(userId, forKey: .userId)
        try container.encode(songId, forKey: .songId)
        try container.encodeIfPresent(chapterId, forKey: .chapterId)
        try container.encodeIfPresent(passageStartVerseId, forKey: .passageStartVerseId)
        try container.encodeIfPresent(passageEndVerseId, forKey: .passageEndVerseId)
        try container.encodeIfPresent(note, forKey: .note)
        try container.encodeIfPresent(upvoteCount, forKey: .upvoteCount)
        try container.encodeIfPresent(createdAt, forKey: .createdAt)
    }
}
