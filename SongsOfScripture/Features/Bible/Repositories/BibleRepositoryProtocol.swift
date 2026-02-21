import Foundation

/// Protocol for Bible data access with caching.
protocol BibleRepositoryProtocol: Sendable {
    func getBooks() async throws -> [BibleBook]
    func getChapters(bookId: Int) async throws -> [BibleChapter]
    func getPassage(bookName: String, chapterNumber: Int, chapterId: Int) async throws -> Passage
}
