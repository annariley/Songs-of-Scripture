import Foundation

/// Supabase service implementation. Handles all communication with the Supabase backend.
final class SupabaseService: SupabaseServiceProtocol {
    private let networkClient: NetworkClient
    private let keychainService: KeychainServiceProtocol
    private let baseURL: String
    private let anonKey: String

    init(
        keychainService: KeychainServiceProtocol,
        networkClient: NetworkClient = .shared,
        baseURL: String = AppConfig.supabaseURL,
        anonKey: String = AppConfig.supabaseAnonKey
    ) {
        self.keychainService = keychainService
        self.networkClient = networkClient
        self.baseURL = baseURL
        self.anonKey = anonKey
    }

    // MARK: - Auth Headers

    private func authHeaders() throws -> [String: String] {
        var headers = [
            "apikey": anonKey,
            "Content-Type": "application/json"
        ]
        if let token = try keychainService.loadString(for: KeychainKeys.supabaseAccessToken) {
            headers["Authorization"] = "Bearer \(token)"
        }
        return headers
    }

    // MARK: - Auth

    func signInWithSpotify(code: String, codeVerifier: String) async throws -> AuthTokenResponse {
        let body = try JSONEncoder().encode([
            "code": code,
            "code_verifier": codeVerifier
        ])

        let endpoint = Endpoint(
            baseURL: baseURL,
            path: AppConfig.EdgeFunctions.spotifyAuthCallback,
            method: .post,
            body: body
        )

        return try await networkClient.request(
            endpoint,
            headers: ["apikey": anonKey, "Content-Type": "application/json"],
            as: AuthTokenResponse.self
        )
    }

    func refreshSpotifyToken() async throws -> TokenRefreshResponse {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: AppConfig.EdgeFunctions.spotifyTokenRefresh,
            method: .post
        )

        return try await networkClient.request(
            endpoint,
            headers: try authHeaders(),
            as: TokenRefreshResponse.self
        )
    }

    func signOut() async throws {
        try keychainService.delete(for: KeychainKeys.supabaseAccessToken)
        try keychainService.delete(for: KeychainKeys.supabaseRefreshToken)
        try keychainService.delete(for: KeychainKeys.spotifyAccessToken)
        try keychainService.delete(for: KeychainKeys.spotifyTokenExpiry)
    }

    func getCurrentUser() async throws -> AuthUser? {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/users",
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "limit", value: "1")
            ]
        )

        let users: [AuthUser] = try await networkClient.request(
            endpoint,
            headers: try authHeaders()
        )
        return users.first
    }

    // MARK: - Bible Data

    func fetchBooks() async throws -> [BibleBook] {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/bible_books",
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "order", value: "book_order.asc")
            ]
        )
        return try await networkClient.request(endpoint, headers: try authHeaders())
    }

    func fetchChapters(bookId: Int) async throws -> [BibleChapter] {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/bible_chapters",
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "book_id", value: "eq.\(bookId)"),
                URLQueryItem(name: "order", value: "chapter_number.asc")
            ]
        )
        return try await networkClient.request(endpoint, headers: try authHeaders())
    }

    func fetchVerses(chapterId: Int) async throws -> [BibleVerse] {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/bible_verses",
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "chapter_id", value: "eq.\(chapterId)"),
                URLQueryItem(name: "order", value: "verse_number.asc")
            ]
        )
        return try await networkClient.request(endpoint, headers: try authHeaders())
    }

    // MARK: - Songs & Links

    func fetchSongsForChapter(chapterId: Int) async throws -> [PassageSongLink] {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/passage_song_links",
            queryItems: [
                URLQueryItem(name: "select", value: "*,song:songs(*)"),
                URLQueryItem(name: "chapter_id", value: "eq.\(chapterId)"),
                URLQueryItem(name: "order", value: "created_at.desc")
            ]
        )
        return try await networkClient.request(endpoint, headers: try authHeaders())
    }

    func createPassageSongLink(_ link: PassageSongLink) async throws -> PassageSongLink {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let body = try encoder.encode(link)

        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/passage_song_links",
            method: .post,
            body: body
        )

        var headers = try authHeaders()
        headers["Prefer"] = "return=representation"

        let links: [PassageSongLink] = try await networkClient.request(endpoint, headers: headers)
        guard let created = links.first else {
            throw APIError.serverError("Failed to create passage song link")
        }
        return created
    }

    func deletePassageSongLink(id: String) async throws {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/passage_song_links",
            method: .delete,
            queryItems: [URLQueryItem(name: "id", value: "eq.\(id)")]
        )
        try await networkClient.requestVoid(endpoint, headers: try authHeaders())
    }

    func upsertSong(_ song: Song) async throws -> Song {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let body = try encoder.encode(song)

        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/songs",
            method: .post,
            queryItems: [URLQueryItem(name: "on_conflict", value: "spotify_track_id")],
            body: body
        )

        var headers = try authHeaders()
        headers["Prefer"] = "return=representation,resolution=merge-duplicates"

        let songs: [Song] = try await networkClient.request(endpoint, headers: headers)
        guard let upserted = songs.first else {
            throw APIError.serverError("Failed to upsert song")
        }
        return upserted
    }

    // MARK: - User Saved Songs

    func fetchUserSavedSongs() async throws -> [Song] {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/user_saved_songs",
            queryItems: [
                URLQueryItem(name: "select", value: "song:songs(*)"),
                URLQueryItem(name: "order", value: "saved_at.desc")
            ]
        )

        struct SavedSongRow: Codable { let song: Song }
        let rows: [SavedSongRow] = try await networkClient.request(endpoint, headers: try authHeaders())
        return rows.map(\.song)
    }

    func saveUserSong(songId: String) async throws {
        let body = try JSONEncoder().encode(["song_id": songId])
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/user_saved_songs",
            method: .post,
            body: body
        )
        try await networkClient.requestVoid(endpoint, headers: try authHeaders())
    }

    func removeUserSong(songId: String) async throws {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/user_saved_songs",
            method: .delete,
            queryItems: [URLQueryItem(name: "song_id", value: "eq.\(songId)")]
        )
        try await networkClient.requestVoid(endpoint, headers: try authHeaders())
    }

    // MARK: - Recommendations

    func fetchRecommendations(chapterId: Int, limit: Int = 20) async throws -> [RecommendationScore] {
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/rest/v1/recommendation_scores",
            queryItems: [
                URLQueryItem(name: "select", value: "*,song:songs(*)"),
                URLQueryItem(name: "chapter_id", value: "eq.\(chapterId)"),
                URLQueryItem(name: "order", value: "score.desc"),
                URLQueryItem(name: "limit", value: "\(limit)")
            ]
        )
        return try await networkClient.request(endpoint, headers: try authHeaders())
    }
}
