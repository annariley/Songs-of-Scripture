import Foundation

/// Protocol for song data access with caching.
protocol SongRepositoryProtocol: Sendable {
    func getSongsForChapter(chapterId: Int) async throws -> [PassageSongLink]
    func linkSongToPassage(spotifyTrack: SpotifyTrack, startVerseId: Int, endVerseId: Int, note: String?) async throws
    func removeLink(id: String) async throws
    func saveToSpotify(trackId: String, songId: String) async throws
    func removeFromSpotify(trackId: String, songId: String) async throws
}
