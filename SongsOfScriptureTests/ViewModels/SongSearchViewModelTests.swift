import Testing
@testable import SongsOfScripture

@Suite("SongSearchViewModel Tests")
struct SongSearchViewModelTests {

    @Test("Search with empty query does nothing")
    @MainActor
    func emptyQueryNoOp() async {
        let vm = makeViewModel()
        vm.searchQuery = "   "
        await vm.search()
        #expect(vm.searchResults.isEmpty)
        #expect(vm.isSearching == false)
    }

    @Test("Search returns results from Spotify")
    @MainActor
    func searchReturnsResults() async {
        let spotify = MockSpotifyService()
        spotify.mockTracks = [makeTrack(id: "track-1", name: "Amazing Grace")]

        let vm = makeViewModel(spotify: spotify)
        vm.searchQuery = "Amazing Grace"
        await vm.search()

        #expect(vm.searchResults.count == 1)
        #expect(vm.searchResults.first?.name == "Amazing Grace")
    }

    @Test("Link song sets savedSuccessfully")
    @MainActor
    func linkSongSuccess() async {
        let vm = makeViewModel()
        let track = makeTrack(id: "track-1", name: "Test Song")

        await vm.linkSong(track, note: "Great song for this passage")
        #expect(vm.savedSuccessfully == true)
    }

    // MARK: - Helpers

    @MainActor
    private func makeViewModel(
        spotify: MockSpotifyService = MockSpotifyService()
    ) -> SongSearchViewModel {
        let songRepo = MockTestSongRepository()
        return SongSearchViewModel(
            chapterId: 1001,
            startVerseId: 1,
            endVerseId: 10,
            spotifyService: spotify,
            songRepository: songRepo
        )
    }

    private func makeTrack(id: String, name: String) -> SpotifyTrack {
        SpotifyTrack(
            id: id,
            name: name,
            artists: [SpotifyArtist(id: "artist-1", name: "Test Artist")],
            album: SpotifyAlbum(id: "album-1", name: "Test Album", images: []),
            durationMs: 240000,
            previewUrl: nil,
            uri: "spotify:track:\(id)",
            externalUrls: SpotifyExternalURLs(spotify: "https://open.spotify.com/track/\(id)")
        )
    }
}

private final class MockTestSongRepository: SongRepositoryProtocol {
    func getSongsForChapter(chapterId: Int) async throws -> [PassageSongLink] { [] }
    func linkSongToPassage(spotifyTrack: SpotifyTrack, startVerseId: Int, endVerseId: Int, note: String?) async throws {}
    func removeLink(id: String) async throws {}
    func saveToSpotify(trackId: String, songId: String) async throws {}
    func removeFromSpotify(trackId: String, songId: String) async throws {}
}
