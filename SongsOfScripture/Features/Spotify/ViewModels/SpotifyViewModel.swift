import Foundation
import Observation

/// ViewModel for Spotify interactions — saving tracks, checking saved status.
@Observable
@MainActor
final class SpotifyViewModel {
    private let spotifyService: SpotifyServiceProtocol
    private let songRepository: SongRepositoryProtocol
    private let authViewModel: AuthViewModel

    var isSaving = false
    var savedTrackIds: Set<String> = []
    var error: AppError?

    init(
        spotifyService: SpotifyServiceProtocol,
        songRepository: SongRepositoryProtocol,
        authViewModel: AuthViewModel
    ) {
        self.spotifyService = spotifyService
        self.songRepository = songRepository
        self.authViewModel = authViewModel
    }

    /// Check which tracks are already saved in the user's Spotify library.
    func checkSavedStatus(trackIds: [String]) async {
        guard !trackIds.isEmpty else { return }

        do {
            try await authViewModel.refreshSpotifyTokenIfNeeded()
            let statuses = try await spotifyService.checkSavedTracks(trackIds: trackIds)
            for (index, trackId) in trackIds.enumerated() where index < statuses.count {
                if statuses[index] {
                    savedTrackIds.insert(trackId)
                }
            }
        } catch {
            // Non-critical — don't show error for this
        }
    }

    /// Save a track to the user's Spotify library.
    func saveToSpotify(trackId: String, songId: String) async {
        isSaving = true
        defer { isSaving = false }

        do {
            try await authViewModel.refreshSpotifyTokenIfNeeded()
            try await songRepository.saveToSpotify(trackId: trackId, songId: songId)
            savedTrackIds.insert(trackId)
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }

    /// Remove a track from the user's Spotify library.
    func removeFromSpotify(trackId: String, songId: String) async {
        do {
            try await authViewModel.refreshSpotifyTokenIfNeeded()
            try await songRepository.removeFromSpotify(trackId: trackId, songId: songId)
            savedTrackIds.remove(trackId)
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }

    func isTrackSaved(_ trackId: String) -> Bool {
        savedTrackIds.contains(trackId)
    }
}
