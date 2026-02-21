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
        spotifyService = SpotifyService(keychainService: keychainService)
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

    /// Creates a container with injected mocks for testing.
    static func forTesting(
        keychainService: KeychainServiceProtocol? = nil,
        supabaseService: SupabaseServiceProtocol? = nil,
        spotifyService: SpotifyServiceProtocol? = nil,
        bibleService: BibleServiceProtocol? = nil,
        songService: SongServiceProtocol? = nil,
        recommendationService: RecommendationServiceProtocol? = nil
    ) -> DependencyContainer {
        let container = DependencyContainer()
        container.keychainService = keychainService ?? MockKeychainService()
        container.supabaseService = supabaseService ?? MockSupabaseService()
        container.spotifyService = spotifyService ?? MockSpotifyService()
        container.bibleService = bibleService ?? MockBibleService()
        container.songService = songService ?? MockSongService()
        container.recommendationService = recommendationService ?? MockRecommendationService()
        return container
    }
}
