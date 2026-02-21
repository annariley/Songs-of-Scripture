import Foundation

/// Protocol for all Spotify Web API interactions.
protocol SpotifyServiceProtocol: Sendable {
    /// Build the Spotify authorization URL for OAuth.
    func buildAuthorizationURL(codeChallenge: String, state: String) -> URL?

    /// Search for tracks on Spotify.
    func searchTracks(query: String, limit: Int) async throws -> [SpotifyTrack]

    /// Get a single track by Spotify ID.
    func getTrack(id: String) async throws -> SpotifyTrack

    /// Save a track to the user's Spotify library.
    func saveTrackToLibrary(trackId: String) async throws

    /// Remove a track from the user's Spotify library.
    func removeTrackFromLibrary(trackId: String) async throws

    /// Check if tracks are saved in the user's library.
    func checkSavedTracks(trackIds: [String]) async throws -> [Bool]

    /// Get the current user's Spotify profile.
    func getCurrentUserProfile() async throws -> SpotifyUserProfile
}
