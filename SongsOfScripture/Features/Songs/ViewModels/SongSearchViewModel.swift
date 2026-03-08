import Foundation
import Observation

/// ViewModel for Spotify song search.
@Observable
@MainActor
final class SongSearchViewModel {
    private let spotifyService: SpotifyServiceProtocol?
    private let songRepository: SongRepositoryProtocol

    var searchQuery = ""
    var searchResults: [SpotifyTrack] = []
    var isSearching = false
    var isSaving = false
    var error: AppError?
    var savedSuccessfully = false

    let chapterId: Int
    /// Whether the user can link songs (requires Spotify connection)
    let canLink: Bool

    init(
        chapterId: Int,
        initialQuery: String = "",
        canLink: Bool = true,
        spotifyService: SpotifyServiceProtocol?,
        songRepository: SongRepositoryProtocol
    ) {
        self.chapterId = chapterId
        self.canLink = canLink
        self.spotifyService = spotifyService
        self.songRepository = songRepository
        self.searchQuery = initialQuery
    }

    func search() async {
        let query = searchQuery.trimmed
        guard !query.isEmpty else { return }
        guard let spotifyService else {
            self.error = .api(.serverError("Spotify service unavailable"))
            return
        }

        isSearching = true
        defer { isSearching = false }

        do {
            searchResults = try await spotifyService.searchTracks(query: query, limit: 20)
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }

    /// Auto-search if an initial query was provided.
    func searchIfNeeded() async {
        if !searchQuery.isEmpty && searchResults.isEmpty {
            await search()
        }
    }

    func linkSong(_ track: SpotifyTrack, note: String? = nil) async {
        isSaving = true
        defer { isSaving = false }

        do {
            try await songRepository.linkSongToPassage(
                spotifyTrack: track,
                chapterId: chapterId,
                note: note
            )
            savedSuccessfully = true
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }
}
