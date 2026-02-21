import Foundation

/// A book of the Bible.
struct BibleBook: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let name: String
    let abbreviation: String
    let testament: Testament
    let bookOrder: Int
    let chapterCount: Int
}

enum Testament: String, Codable, Sendable {
    case oldTestament = "OT"
    case newTestament = "NT"

    var displayName: String {
        switch self {
        case .oldTestament: return "Old Testament"
        case .newTestament: return "New Testament"
        }
    }
}
