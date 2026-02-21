import Foundation

/// A single Bible verse with its text.
struct BibleVerse: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let chapterId: Int
    let verseNumber: Int
    var text: String?

    init(id: Int, chapterId: Int, verseNumber: Int, text: String? = nil) {
        self.id = id
        self.chapterId = chapterId
        self.verseNumber = verseNumber
        self.text = text
    }
}

/// A passage is a range of verses within a chapter, with their text loaded.
struct Passage: Sendable {
    let bookName: String
    let chapterNumber: Int
    let verses: [BibleVerse]

    var reference: String {
        guard let first = verses.first, let last = verses.last else { return "" }
        if first.verseNumber == last.verseNumber {
            return "\(bookName) \(chapterNumber):\(first.verseNumber)"
        }
        return "\(bookName) \(chapterNumber):\(first.verseNumber)-\(last.verseNumber)"
    }
}
