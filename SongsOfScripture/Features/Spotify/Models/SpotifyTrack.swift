import Foundation

/// A Spotify track from search results.
struct SpotifyTrack: Codable, Identifiable, Sendable {
    let id: String
    let name: String
    let artists: [SpotifyArtist]
    let album: SpotifyAlbum
    let durationMs: Int
    let previewUrl: String?
    let uri: String
    let externalUrls: SpotifyExternalURLs

    var primaryArtistName: String {
        artists.first?.name ?? "Unknown Artist"
    }

    var albumArtURL: String? {
        album.images.first?.url
    }

    /// Convert to our internal Song model for database storage.
    func toSong() -> Song {
        Song(
            id: UUID().uuidString,
            spotifyTrackId: id,
            title: name,
            artistName: primaryArtistName,
            albumName: album.name,
            albumArtUrl: albumArtURL,
            durationMs: durationMs,
            previewUrl: previewUrl,
            genres: nil,
            keywords: nil,
            createdAt: nil,
            updatedAt: nil
        )
    }
}

struct SpotifyArtist: Codable, Sendable {
    let id: String
    let name: String
}

struct SpotifyAlbum: Codable, Sendable {
    let id: String
    let name: String
    let images: [SpotifyImage]
}

struct SpotifyImage: Codable, Sendable {
    let url: String
    let height: Int?
    let width: Int?
}

struct SpotifyExternalURLs: Codable, Sendable {
    let spotify: String?
}

/// Spotify search response wrapper.
struct SpotifySearchResponse: Codable, Sendable {
    let tracks: SpotifyTrackPage?
}

struct SpotifyTrackPage: Codable, Sendable {
    let items: [SpotifyTrack]
    let total: Int
    let offset: Int
    let limit: Int
}

/// Spotify user profile.
struct SpotifyUserProfile: Codable, Sendable {
    let id: String
    let displayName: String?
    let email: String?
    let images: [SpotifyImage]?
}
