import Foundation

/// Spotify Web API client.
final class SpotifyService: SpotifyServiceProtocol {
    private let networkClient: NetworkClient
    private let keychainService: KeychainServiceProtocol
    private let baseURL = "https://api.spotify.com/v1"
    private let accountsURL = "https://accounts.spotify.com"

    init(
        keychainService: KeychainServiceProtocol,
        networkClient: NetworkClient = .shared
    ) {
        self.keychainService = keychainService
        self.networkClient = networkClient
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
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/search",
            queryItems: [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "type", value: "track"),
                URLQueryItem(name: "limit", value: "\(limit)")
            ]
        )

        let response: SpotifySearchResponse = try await networkClient.request(
            endpoint,
            headers: try spotifyHeaders()
        )
        return response.tracks?.items ?? []
    }

    // MARK: - Track Operations

    func getTrack(id: String) async throws -> SpotifyTrack {
        let endpoint = Endpoint(baseURL: baseURL, path: "/tracks/\(id)")
        return try await networkClient.request(endpoint, headers: try spotifyHeaders())
    }

    func saveTrackToLibrary(trackId: String) async throws {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/me/tracks",
            method: .put,
            body: try JSONEncoder().encode(["ids": [trackId]])
        )
        try await networkClient.requestVoid(endpoint, headers: try spotifyHeaders())
    }

    func removeTrackFromLibrary(trackId: String) async throws {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/me/tracks",
            method: .delete,
            body: try JSONEncoder().encode(["ids": [trackId]])
        )
        try await networkClient.requestVoid(endpoint, headers: try spotifyHeaders())
    }

    func checkSavedTracks(trackIds: [String]) async throws -> [Bool] {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/me/tracks/contains",
            queryItems: [URLQueryItem(name: "ids", value: trackIds.joined(separator: ","))]
        )
        return try await networkClient.request(endpoint, headers: try spotifyHeaders())
    }

    // MARK: - User Profile

    func getCurrentUserProfile() async throws -> SpotifyUserProfile {
        let endpoint = Endpoint(baseURL: baseURL, path: "/me")
        return try await networkClient.request(endpoint, headers: try spotifyHeaders())
    }
}
