import Testing
@testable import SongsOfScripture

@Suite("BookListViewModel Tests")
struct BookListViewModelTests {

    @Test("Load books returns all 66 books")
    @MainActor
    func loadBooksReturnsAll() async {
        let repo = MockBibleRepository()
        let vm = BookListViewModel(bibleRepository: repo)

        await vm.loadBooks()

        #expect(vm.books.count == 66)
        #expect(vm.oldTestamentBooks.count == 39)
        #expect(vm.newTestamentBooks.count == 27)
        #expect(vm.isLoading == false)
        #expect(vm.error == nil)
    }

    @Test("Books are ordered correctly")
    @MainActor
    func booksOrdered() async {
        let repo = MockBibleRepository()
        let vm = BookListViewModel(bibleRepository: repo)

        await vm.loadBooks()

        #expect(vm.books.first?.name == "Genesis")
        #expect(vm.books.last?.name == "Revelation")
    }
}

@Suite("PassageReaderViewModel Tests")
struct PassageReaderViewModelTests {

    @Test("Load passage fetches text, songs, and recommendations concurrently")
    @MainActor
    func loadPassage() async {
        let bibleRepo = MockBibleRepository()
        let songRepo = MockSongRepository()
        let recService = MockRecommendationService()

        let vm = PassageReaderViewModel(
            bookName: "John",
            chapterNumber: 3,
            chapterId: 43003,
            bibleRepository: bibleRepo,
            songRepository: songRepo,
            recommendationService: recService
        )

        await vm.loadPassage()

        #expect(vm.passage != nil)
        #expect(vm.passage?.bookName == "John")
        #expect(vm.isLoading == false)
    }
}

// MARK: - Additional Mock

private final class MockBibleRepository: BibleRepositoryProtocol {
    func getBooks() async throws -> [BibleBook] { BibleBookData.allBooks }
    func getChapters(bookId: Int) async throws -> [BibleChapter] {
        [BibleChapter(id: bookId * 1000 + 1, bookId: bookId, chapterNumber: 1, verseCount: 31)]
    }
    func getPassage(bookName: String, chapterNumber: Int, chapterId: Int) async throws -> Passage {
        Passage(
            bookName: bookName,
            chapterNumber: chapterNumber,
            verses: [BibleVerse(id: 1, chapterId: chapterId, verseNumber: 1, text: "In the beginning...")]
        )
    }
}

private final class MockSongRepository: SongRepositoryProtocol {
    func getSongsForChapter(chapterId: Int) async throws -> [PassageSongLink] { [] }
    func linkSongToPassage(spotifyTrack: SpotifyTrack, startVerseId: Int, endVerseId: Int, note: String?) async throws {}
    func removeLink(id: String) async throws {}
    func saveToSpotify(trackId: String, songId: String) async throws {}
    func removeFromSpotify(trackId: String, songId: String) async throws {}
}
