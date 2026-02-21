import Foundation

/// Fetches Bible passage text from bible-api.com (free, no key required).
final class BibleService: BibleServiceProtocol {
    private let networkClient: NetworkClient
    private let baseURL: String

    init(networkClient: NetworkClient = .shared, baseURL: String = AppConfig.bibleAPIBaseURL) {
        self.networkClient = networkClient
        self.baseURL = baseURL
    }

    func fetchPassageText(reference: String) async throws -> BibleAPIResponse {
        let encoded = reference.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? reference
        let endpoint = Endpoint(
            baseURL: baseURL,
            path: "/\(encoded)",
            queryItems: [URLQueryItem(name: "verse_numbers", value: "true")]
        )
        return try await networkClient.request(endpoint)
    }
}
