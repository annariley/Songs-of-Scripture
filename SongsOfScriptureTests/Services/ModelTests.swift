import Testing
@testable import SongsOfScripture

@Suite("BibleBookData Tests")
struct BibleBookDataTests {

    @Test("All 66 books are present")
    func allBooksPresent() {
        #expect(BibleBookData.allBooks.count == 66)
    }

    @Test("39 OT books and 27 NT books")
    func testamentCounts() {
        let ot = BibleBookData.allBooks.filter { $0.testament == .oldTestament }
        let nt = BibleBookData.allBooks.filter { $0.testament == .newTestament }
        #expect(ot.count == 39)
        #expect(nt.count == 27)
    }

    @Test("First book is Genesis, last is Revelation")
    func bookOrder() {
        #expect(BibleBookData.allBooks.first?.name == "Genesis")
        #expect(BibleBookData.allBooks.last?.name == "Revelation")
    }

    @Test("Psalms has 150 chapters")
    func psalmsChapters() {
        let psalms = BibleBookData.allBooks.first { $0.name == "Psalms" }
        #expect(psalms?.chapterCount == 150)
    }

    @Test("Chapter ID computation is deterministic")
    func chapterIdComputation() {
        let id = BibleBookData.chapterId(bookId: 43, chapter: 3)
        #expect(id == 43003) // John 3
    }
}

@Suite("Song Model Tests")
struct SongModelTests {

    @Test("Formatted duration converts ms to mm:ss")
    func formattedDuration() {
        let song = Song(id: "1", spotifyTrackId: "abc", title: "Test", artistName: "Artist",
                       albumName: nil, albumArtUrl: nil, durationMs: 225000, previewUrl: nil,
                       genres: nil, keywords: nil, createdAt: nil, updatedAt: nil)
        #expect(song.formattedDuration == "3:45")
    }

    @Test("Spotify URI format is correct")
    func spotifyURI() {
        let song = Song(id: "1", spotifyTrackId: "abc123", title: "Test", artistName: "Artist",
                       albumName: nil, albumArtUrl: nil, durationMs: nil, previewUrl: nil,
                       genres: nil, keywords: nil, createdAt: nil, updatedAt: nil)
        #expect(song.spotifyURI == "spotify:track:abc123")
    }

    @Test("Nil duration returns nil formatted string")
    func nilDuration() {
        let song = Song(id: "1", spotifyTrackId: "abc", title: "Test", artistName: "Artist",
                       albumName: nil, albumArtUrl: nil, durationMs: nil, previewUrl: nil,
                       genres: nil, keywords: nil, createdAt: nil, updatedAt: nil)
        #expect(song.formattedDuration == nil)
    }
}

@Suite("MatchReasons Tests")
struct MatchReasonsTests {

    @Test("Summary with keywords and themes")
    func fullSummary() {
        let reasons = MatchReasons(keywordMatches: ["grace", "love"], themeMatches: ["forgiveness"], genreBoost: 0.1, communitySignal: 0.05)
        #expect(reasons.summary.contains("grace"))
        #expect(reasons.summary.contains("forgiveness"))
    }

    @Test("Empty reasons returns default text")
    func emptySummary() {
        let reasons = MatchReasons(keywordMatches: nil, themeMatches: nil, genreBoost: nil, communitySignal: nil)
        #expect(reasons.summary == "Recommended for you")
    }
}
