import Foundation

/// Protocol for fetching Bible passage text from a public API.
protocol BibleServiceProtocol: Sendable {
    /// Fetch the text of a passage (e.g., "John 3" or "Genesis 1:1-10").
    func fetchPassageText(reference: String) async throws -> BibleAPIResponse
}

/// Response from bible-api.com
struct BibleAPIResponse: Codable, Sendable {
    let reference: String
    let verses: [BibleAPIVerse]
    let text: String
    let translationId: String?
    let translationName: String?
    let translationNote: String?
}

struct BibleAPIVerse: Codable, Sendable {
    let bookId: String?
    let bookName: String?
    let chapter: Int
    let verse: Int
    let text: String
}
