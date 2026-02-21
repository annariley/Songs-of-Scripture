import Foundation
import Observation

/// ViewModel for Spotify song search.
@Observable
@MainActor
final class SongSearchViewModel {
    private let spotifyService: SpotifyServiceProtocol
    private let songRepository: SongRepositoryProtocol

    var searchQuery = ""
    var searchResults: [SpotifyTrack] = []
    var isSearching = false
    var isSaving = false
    var error: AppError?
    var savedSuccessfully = false

    let chapterId: Int
    let startVerseId: Int
    let endVerseId: Int

    init(
        chapterId: Int,
        startVerseId: Int,
        endVerseId: Int,
        spotifyService: SpotifyServiceProtocol,
        songRepository: SongRepositoryProtocol
    ) {
        self.chapterId = chapterId
        self.startVerseId = startVerseId
        self.endVerseId = endVerseId
        self.spotifyService = spotifyService
        self.songRepository = songRepository
    }

    func search() async {
        let query = searchQuery.trimmed
        guard !query.isEmpty else { return }

        isSearching = true
        defer { isSearching = false }

        do {
            searchResults = try await spotifyService.searchTracks(query: query, limit: 20)
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }

    func linkSong(_ track: SpotifyTrack, note: String? = nil) async {
        isSaving = true
        defer { isSaving = false }

        do {
            try await songRepository.linkSongToPassage(
                spotifyTrack: track,
                startVerseId: startVerseId,
                endVerseId: endVerseId,
                note: note
            )
            savedSuccessfully = true
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }
}
