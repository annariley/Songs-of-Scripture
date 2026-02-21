import Foundation

/// Represents the authenticated user in the app.
struct AuthUser: Codable, Identifiable, Sendable {
    let id: String
    let spotifyUserId: String?
    let displayName: String?
    let avatarUrl: String?
    let createdAt: Date?

    init(id: String, spotifyUserId: String? = nil, displayName: String? = nil, avatarUrl: String? = nil, createdAt: Date? = nil) {
        self.id = id
        self.spotifyUserId = spotifyUserId
        self.displayName = displayName
        self.avatarUrl = avatarUrl
        self.createdAt = createdAt
    }
}

/// Response from the spotify-auth-callback Edge Function.
struct AuthTokenResponse: Codable, Sendable {
    let supabaseAccessToken: String
    let supabaseRefreshToken: String
    let spotifyAccessToken: String
    let spotifyExpiresIn: Int
}

/// Response from the spotify-token-refresh Edge Function.
struct TokenRefreshResponse: Codable, Sendable {
    let spotifyAccessToken: String
    let spotifyExpiresIn: Int
}
