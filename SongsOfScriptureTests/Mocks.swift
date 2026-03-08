import Foundation

// MARK: - Mock Services for Testing

final class MockKeychainService: KeychainServiceProtocol {
    var storage: [String: Data] = [:]

    func save(_ data: Data, for key: String) throws { storage[key] = data }
    func load(for key: String) throws -> Data? { storage[key] }
    func delete(for key: String) throws { storage.removeValue(forKey: key) }
    func saveString(_ value: String, for key: String) throws {
        storage[key] = value.data(using: .utf8)
    }
    func loadString(for key: String) throws -> String? {
        guard let data = storage[key] else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

final class MockSupabaseService: SupabaseServiceProtocol {
    var mockUser: AuthUser?
    var mockBooks: [BibleBook] = BibleBookData.allBooks
    var mockChapters: [BibleChapter] = []
    var mockVerses: [BibleVerse] = []
    var mockLinks: [PassageSongLink] = []
    var mockSavedSongs: [Song] = []
    var mockRecommendations: [RecommendationScore] = []

    func signInWithSpotify(code: String, codeVerifier: String) async throws -> AuthTokenResponse {
        AuthTokenResponse(supabaseAccessToken: "mock_sb_token", supabaseRefreshToken: "mock_sb_refresh", spotifyAccessToken: "mock_sp_token", spotifyExpiresIn: 3600)
    }
    func refreshSpotifyToken() async throws -> TokenRefreshResponse {
        TokenRefreshResponse(spotifyAccessToken: "mock_sp_token_refreshed", spotifyExpiresIn: 3600)
    }
    func signOut() async throws {}
    func getCurrentUser() async throws -> AuthUser? { mockUser }
    func fetchBooks() async throws -> [BibleBook] { mockBooks }
    func fetchChapters(bookId: Int) async throws -> [BibleChapter] { mockChapters }
    func fetchVerses(chapterId: Int) async throws -> [BibleVerse] { mockVerses }
    func fetchSongsForChapter(chapterId: Int) async throws -> [PassageSongLink] { mockLinks }
    func createPassageSongLink(_ link: PassageSongLink) async throws -> PassageSongLink { link }
    func deletePassageSongLink(id: String) async throws {}
    func upsertSong(_ song: Song) async throws -> Song { song }
    func fetchUserSavedSongs() async throws -> [Song] { mockSavedSongs }
    func saveUserSong(songId: String) async throws {}
    func removeUserSong(songId: String) async throws {}
    func fetchRecommendations(chapterId: Int, limit: Int) async throws -> [RecommendationScore] { mockRecommendations }
}

final class MockSpotifyService: SpotifyServiceProtocol {
    var mockTracks: [SpotifyTrack] = []
    var savedTrackIds: Set<String> = []

    func buildAuthorizationURL(codeChallenge: String, state: String) -> URL? {
        URL(string: "https://accounts.spotify.com/authorize?mock=true")
    }
    func searchTracks(query: String, limit: Int) async throws -> [SpotifyTrack] { mockTracks }
    func getTrack(id: String) async throws -> SpotifyTrack {
        guard let track = mockTracks.first(where: { $0.id == id }) else { throw APIError.notFound }
        return track
    }
    func saveTrackToLibrary(trackId: String) async throws { savedTrackIds.insert(trackId) }
    func removeTrackFromLibrary(trackId: String) async throws { savedTrackIds.remove(trackId) }
    func checkSavedTracks(trackIds: [String]) async throws -> [Bool] {
        trackIds.map { savedTrackIds.contains($0) }
    }
    func getCurrentUserProfile() async throws -> SpotifyUserProfile {
        SpotifyUserProfile(id: "mock_user", displayName: "Test User", email: "test@test.com", images: nil)
    }
}

final class MockBibleService: BibleServiceProtocol {
    func fetchPassageText(reference: String) async throws -> BibleAPIResponse {
        BibleAPIResponse(
            reference: reference,
            verses: [
                BibleAPIVerse(bookId: nil, bookName: "John", chapter: 3, verse: 16, text: "For God so loved the world...")
            ],
            text: "For God so loved the world...",
            translationId: "web",
            translationName: "World English Bible",
            translationNote: nil
        )
    }
}

final class MockSongService: SongServiceProtocol {
    var mockLinks: [PassageSongLink] = []
    var mockSavedSongs: [Song] = []

    func fetchSongsForChapter(chapterId: Int) async throws -> [PassageSongLink] { mockLinks }
    func createLink(songId: String, chapterId: Int, startVerseNum: Int?, endVerseNum: Int?, note: String?) async throws -> PassageSongLink {
        PassageSongLink(id: UUID().uuidString, userId: "mock", songId: songId, chapterId: chapterId, passageStartVerseId: startVerseNum, passageEndVerseId: endVerseNum, note: note, upvoteCount: 0, createdAt: nil)
    }
    func deleteLink(id: String) async throws {}
    func upsertSong(_ song: Song) async throws -> Song { song }
    func fetchUserSavedSongs() async throws -> [Song] { mockSavedSongs }
    func saveUserSong(songId: String) async throws {}
    func removeUserSong(songId: String) async throws {}
}

final class MockRecommendationService: RecommendationServiceProtocol {
    var mockRecommendations: [RecommendationScore] = []
    func fetchRecommendations(chapterId: Int, limit: Int) async throws -> [RecommendationScore] { mockRecommendations }
}
