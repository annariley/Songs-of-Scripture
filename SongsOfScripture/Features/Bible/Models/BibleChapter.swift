import Foundation

/// A chapter within a Bible book.
struct BibleChapter: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let bookId: Int
    let chapterNumber: Int
    let verseCount: Int
}
