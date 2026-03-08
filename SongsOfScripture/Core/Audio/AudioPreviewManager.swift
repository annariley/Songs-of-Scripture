import Foundation
import AVFoundation
import Observation
import Combine

/// Manages audio preview state across the app.
/// Tracks which Spotify embed is currently "active" so only one plays at a time.
@Observable
@MainActor
final class AudioPreviewManager {
    static let shared = AudioPreviewManager()

    /// The Spotify track ID currently selected for preview.
    private(set) var currentTrackId: String?

    private init() {}

    /// Set the active preview track. Pass nil to dismiss.
    func setActive(trackId: String?) {
        if currentTrackId == trackId {
            currentTrackId = nil // toggle off
        } else {
            currentTrackId = trackId
        }
    }

    /// Check if a given track is the active preview.
    func isActive(trackId: String) -> Bool {
        currentTrackId == trackId
    }

    /// Build the Spotify embed URL for a track.
    static func embedURL(for spotifyTrackId: String) -> URL? {
        URL(string: "https://open.spotify.com/embed/track/\(spotifyTrackId)?utm_source=generator&theme=0")
    }
}
