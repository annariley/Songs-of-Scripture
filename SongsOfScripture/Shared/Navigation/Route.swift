import Foundation

/// Type-safe navigation routes
enum Route: Hashable {
    case bookList
    case chapterList(bookId: Int, bookName: String)
    case passageReader(chapterId: Int, bookName: String, chapterNumber: Int)
    case songList(chapterId: Int)
    case songSearch(chapterId: Int, startVerseId: Int, endVerseId: Int)
    case songDetail(songId: String)
    case profile
}
