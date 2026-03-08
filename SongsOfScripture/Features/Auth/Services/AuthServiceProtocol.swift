import Foundation

// MARK: - Configuration

/// App-wide configuration. Copy Secrets.xcconfig.example to Secrets.xcconfig and fill in your values.
enum AppConfig {
    static let supabaseURL = "https://YOUR_PROJECT_REF.supabase.co"
    static let supabaseAnonKey = "YOUR_SUPABASE_ANON_KEY"

    static let spotifyClientId = "YOUR_SPOTIFY_CLIENT_ID"
    static let spotifyRedirectURI = "songsofscripture://spotify-callback"
    static let spotifyScopes = "user-read-email user-read-private user-library-read user-library-modify"

    static let bibleAPIBaseURL = "https://bible-api.com" // Free, no key required

    enum EdgeFunctions {
        static let spotifyAuthCallback = "/functions/v1/spotify-auth-callback"
        static let spotifyTokenRefresh = "/functions/v1/spotify-token-refresh"
        static let computeRecommendations = "/functions/v1/compute-recommendations"
    }
}

// MARK: - Supabase Service Protocol

protocol SupabaseServiceProtocol: Sendable {
    // Auth
    func signInWithSpotify(code: String, codeVerifier: String) async throws -> AuthTokenResponse
    func refreshSpotifyToken() async throws -> TokenRefreshResponse
    func signOut() async throws
    func getCurrentUser() async throws -> AuthUser?

    // Bible data
    func fetchBooks() async throws -> [BibleBook]
    func fetchChapters(bookId: Int) async throws -> [BibleChapter]
    func fetchVerses(chapterId: Int) async throws -> [BibleVerse]

    // Songs & Links
    func fetchSongsForChapter(chapterId: Int) async throws -> [PassageSongLink]
    func createPassageSongLink(_ link: PassageSongLink) async throws -> PassageSongLink
    func deletePassageSongLink(id: String) async throws
    func upsertSong(_ song: Song) async throws -> Song

    // User saved songs
    func fetchUserSavedSongs() async throws -> [Song]
    func saveUserSong(songId: String) async throws
    func removeUserSong(songId: String) async throws

    // Recommendations
    func fetchRecommendations(chapterId: Int, limit: Int) async throws -> [RecommendationScore]
}
