import Foundation

/// Lightweight dependency injection container.
/// All services are registered as protocol types for testability.
@MainActor
final class DependencyContainer {
    static let shared = DependencyContainer()

    // MARK: - Services

    private(set) var keychainService: KeychainServiceProtocol!
    private(set) var supabaseService: SupabaseServiceProtocol!
    private(set) var spotifyService: SpotifyServiceProtocol!
    private(set) var bibleService: BibleServiceProtocol!
    private(set) var songService: SongServiceProtocol!
    private(set) var recommendationService: RecommendationServiceProtocol!

    // MARK: - Repositories

    private(set) var bibleRepository: BibleRepositoryProtocol!
    private(set) var songRepository: SongRepositoryProtocol!

    // MARK: - ViewModels

    private(set) var authViewModel: AuthViewModel!

    // MARK: - Registration

    func registerAll() {
        // Core
        keychainService = KeychainService()

        // Services
        supabaseService = SupabaseService(keychainService: keychainService)

        // SpotifyService with auto-refresh: on 401, call Edge Function to get new token
        let ks = keychainService!
        let ss = supabaseService!
        spotifyService = SpotifyService(keychainService: keychainService, tokenRefresher: {
            let response = try await ss.refreshSpotifyToken()
            try ks.saveString(response.spotifyAccessToken, for: KeychainKeys.spotifyAccessToken)
            let newExpiry = Date().addingTimeInterval(TimeInterval(response.spotifyExpiresIn))
            try ks.saveString(newExpiry.iso8601String, for: KeychainKeys.spotifyTokenExpiry)
        })
        bibleService = BibleService()
        songService = SongService(supabaseService: supabaseService)
        recommendationService = RecommendationService(supabaseService: supabaseService)

        // Repositories
        bibleRepository = BibleRepository(
            bibleService: bibleService,
            cacheManager: CacheManager.shared
        )
        songRepository = SongRepository(
            songService: songService,
            spotifyService: spotifyService,
            cacheManager: CacheManager.shared
        )

        // ViewModels
        authViewModel = AuthViewModel(
            supabaseService: supabaseService,
            spotifyService: spotifyService,
            keychainService: keychainService
        )
    }

    #if DEBUG
    /// Creates a container with injected mocks for testing.
    /// Import SongsOfScriptureTests Mocks.swift to use this.
    static func forTesting() -> DependencyContainer {
        // Mocks are defined in the test target.
        // This method is overridden in tests.
        return DependencyContainer()
    }
    #endif
}
