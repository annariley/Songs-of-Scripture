import Foundation

/// Protocol for song data access.
protocol SongServiceProtocol: Sendable {
    func fetchSongsForChapter(chapterId: Int) async throws -> [PassageSongLink]
    func createLink(songId: String, chapterId: Int, startVerseNum: Int?, endVerseNum: Int?, note: String?) async throws -> PassageSongLink
    func deleteLink(id: String) async throws
    func upsertSong(_ song: Song) async throws -> Song
    func fetchUserSavedSongs() async throws -> [Song]
    func saveUserSong(songId: String) async throws
    func removeUserSong(songId: String) async throws
}
