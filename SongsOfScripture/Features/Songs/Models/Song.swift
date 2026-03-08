import Foundation

/// A song with Spotify metadata, stored in our database.
struct Song: Codable, Identifiable, Sendable, Hashable {
    let id: String
    let spotifyTrackId: String
    let title: String
    let artistName: String
    let albumName: String?
    let albumArtUrl: String?
    let durationMs: Int?
    let previewUrl: String?
    let genres: [String]?
    let keywords: [String]?
    let createdAt: String?
    let updatedAt: String?

    /// Formatted duration string (e.g., "3:45").
    var formattedDuration: String? {
        guard let ms = durationMs else { return nil }
        let totalSeconds = ms / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    /// Spotify deep link to open the track in Spotify app.
    var spotifyURI: String {
        "spotify:track:\(spotifyTrackId)"
    }

    /// Spotify web URL.
    var spotifyWebURL: URL? {
        URL(string: "https://open.spotify.com/track/\(spotifyTrackId)")
    }
}
