import Foundation
import SwiftData

/// Cached Bible passage text fetched from the public Bible API.
@Model
final class CachedPassage {
    @Attribute(.unique) var chapterId: Int
    var bookName: String
    var chapterNumber: Int
    var verses: [CachedVerse]
    var fetchedAt: Date

    init(chapterId: Int, bookName: String, chapterNumber: Int, verses: [CachedVerse]) {
        self.chapterId = chapterId
        self.bookName = bookName
        self.chapterNumber = chapterNumber
        self.verses = verses
        self.fetchedAt = Date()
    }

    /// Returns true if the cache entry is older than the given interval.
    func isStale(after interval: TimeInterval = 86400 * 7) -> Bool {
        Date().timeIntervalSince(fetchedAt) > interval
    }
}

/// A single cached verse within a passage.
struct CachedVerse: Codable {
    let verseNumber: Int
    let text: String
}

/// Cached song metadata from Supabase/Spotify.
@Model
final class CachedSong {
    @Attribute(.unique) var spotifyTrackId: String
    var title: String
    var artistName: String
    var albumName: String?
    var albumArtURL: String?
    var durationMs: Int?
    var previewURL: String?
    var fetchedAt: Date

    init(
        spotifyTrackId: String,
        title: String,
        artistName: String,
        albumName: String? = nil,
        albumArtURL: String? = nil,
        durationMs: Int? = nil,
        previewURL: String? = nil
    ) {
        self.spotifyTrackId = spotifyTrackId
        self.title = title
        self.artistName = artistName
        self.albumName = albumName
        self.albumArtURL = albumArtURL
        self.durationMs = durationMs
        self.previewURL = previewURL
        self.fetchedAt = Date()
    }
}

/// Cached Bible book list for offline access.
@Model
final class CachedBibleBook {
    @Attribute(.unique) var bookId: Int
    var name: String
    var abbreviation: String
    var testament: String
    var bookOrder: Int
    var chapterCount: Int

    init(bookId: Int, name: String, abbreviation: String, testament: String, bookOrder: Int, chapterCount: Int) {
        self.bookId = bookId
        self.name = name
        self.abbreviation = abbreviation
        self.testament = testament
        self.bookOrder = bookOrder
        self.chapterCount = chapterCount
    }
}
