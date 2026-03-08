import Foundation

/// Song repository — orchestrates Supabase and Spotify interactions.
final class SongRepository: SongRepositoryProtocol {
    private let songService: SongServiceProtocol
    private let spotifyService: SpotifyServiceProtocol
    private let cacheManager: CacheManager

    init(songService: SongServiceProtocol, spotifyService: SpotifyServiceProtocol, cacheManager: CacheManager) {
        self.songService = songService
        self.spotifyService = spotifyService
        self.cacheManager = cacheManager
    }

    func getSongsForChapter(chapterId: Int) async throws -> [PassageSongLink] {
        try await songService.fetchSongsForChapter(chapterId: chapterId)
    }

    func linkSongToPassage(spotifyTrack: SpotifyTrack, chapterId: Int, note: String?) async throws {
        // 1. Upsert the song into our database
        let song = try await songService.upsertSong(spotifyTrack.toSong())

        // 2. Create the passage-song link
        _ = try await songService.createLink(
            songId: song.id,
            chapterId: chapterId,
            startVerseNum: nil,
            endVerseNum: nil,
            note: note
        )
    }

    func removeLink(id: String) async throws {
        try await songService.deleteLink(id: id)
    }

    func saveToSpotify(trackId: String, songId: String) async throws {
        // Save to Spotify library
        try await spotifyService.saveTrackToLibrary(trackId: trackId)

        // Record in our database
        try await songService.saveUserSong(songId: songId)
    }

    func removeFromSpotify(trackId: String, songId: String) async throws {
        try await spotifyService.removeTrackFromLibrary(trackId: trackId)
        try await songService.removeUserSong(songId: songId)
    }
}
