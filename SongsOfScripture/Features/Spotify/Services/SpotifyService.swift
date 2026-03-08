import Foundation

/// Spotify Web API client.
final class SpotifyService: SpotifyServiceProtocol {
    private let networkClient: NetworkClient
    private let keychainService: KeychainServiceProtocol
    private let baseURL = "https://api.spotify.com/v1"
    private let accountsURL = "https://accounts.spotify.com"

    /// Injected token refresher — calls the Supabase Edge Function.
    private let tokenRefresher: (() async throws -> Void)?

    init(
        keychainService: KeychainServiceProtocol,
        networkClient: NetworkClient = .shared,
        tokenRefresher: (() async throws -> Void)? = nil
    ) {
        self.keychainService = keychainService
        self.networkClient = networkClient
        self.tokenRefresher = tokenRefresher
    }

    // MARK: - Auth Headers

    private func spotifyHeaders() throws -> [String: String] {
        guard let token = try keychainService.loadString(for: KeychainKeys.spotifyAccessToken) else {
            throw APIError.unauthorized
        }
        return [
            "Authorization": "Bearer \(token)",
            "Content-Type": "application/json"
        ]
    }

    // MARK: - Auto-Retry with Token Refresh

    /// Execute a Spotify API call; on 401, refresh the token and retry once.
    private func withAutoRefresh<T>(_ operation: () async throws -> T) async throws -> T {
        do {
            return try try await operation()
        } catch let error as APIError {
            if case .httpError(let status, _) = error, status == 401, let refresher = tokenRefresher {
                // Attempt token refresh
                try await refresher()
                // Retry with new token
                return try await operation()
            }
            throw error
        }
    }

    // MARK: - OAuth

    func buildAuthorizationURL(codeChallenge: String, state: String) -> URL? {
        var components = URLComponents(string: "\(accountsURL)/authorize")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: AppConfig.spotifyClientId),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "redirect_uri", value: AppConfig.spotifyRedirectURI),
            URLQueryItem(name: "scope", value: AppConfig.spotifyScopes),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "code_challenge", value: codeChallenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "show_dialog", value: "true")
        ]
        return components?.url
    }

    // MARK: - Search

    func searchTracks(query: String, limit: Int = 20) async throws -> [SpotifyTrack] {
        try await withAutoRefresh {
            var queryItems = [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "type", value: "track"),
                URLQueryItem(name: "market", value: "from_token"),
                URLQueryItem(name: "offset", value: "0"),
            ]
            if limit != 20 {
                queryItems.append(URLQueryItem(name: "limit", value: String(limit)))
            }

            let endpoint = Endpoint(
                baseURL: self.baseURL,
                path: "/search",
                queryItems: queryItems
            )

            let response: SpotifySearchResponse = try await self.networkClient.request(
                endpoint,
                headers: try self.spotifyHeaders()
            )
            return response.tracks?.items ?? []
        }
    }

    // MARK: - Track Operations

    func getTrack(id: String) async throws -> SpotifyTrack {
        try await withAutoRefresh {
            let endpoint = Endpoint(baseURL: self.baseURL, path: "/tracks/\(id)")
            return try await self.networkClient.request(endpoint, headers: try self.spotifyHeaders())
        }
    }

    func saveTrackToLibrary(trackId: String) async throws {
        try await withAutoRefresh {
            let endpoint = Endpoint(
                baseURL: self.baseURL,
                path: "/me/tracks",
                method: .put,
                body: try JSONEncoder().encode(["ids": [trackId]])
            )
            try await self.networkClient.requestVoid(endpoint, headers: try self.spotifyHeaders())
        }
    }

    func removeTrackFromLibrary(trackId: String) async throws {
        try await withAutoRefresh {
            let endpoint = Endpoint(
                baseURL: self.baseURL,
                path: "/me/tracks",
                method: .delete,
                body: try JSONEncoder().encode(["ids": [trackId]])
            )
            try await self.networkClient.requestVoid(endpoint, headers: try self.spotifyHeaders())
        }
    }

    func checkSavedTracks(trackIds: [String]) async throws -> [Bool] {
        try await withAutoRefresh {
            let endpoint = Endpoint(
                baseURL: self.baseURL,
                path: "/me/tracks/contains",
                queryItems: [URLQueryItem(name: "ids", value: trackIds.joined(separator: ","))]
            )
            return try await self.networkClient.request(endpoint, headers: try self.spotifyHeaders())
        }
    }

    // MARK: - User Profile

    func getCurrentUserProfile() async throws -> SpotifyUserProfile {
        try await withAutoRefresh {
            let endpoint = Endpoint(baseURL: self.baseURL, path: "/me")
            return try await self.networkClient.request(endpoint, headers: try self.spotifyHeaders())
        }
    }
}
