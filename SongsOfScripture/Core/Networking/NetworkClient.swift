import Foundation

/// Generic async HTTP client for all API communication.
actor NetworkClient {
    static let shared = NetworkClient()

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(session: URLSession = .shared) {
        self.session = session

        self.decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601

        self.encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
    }

    /// Perform a request and decode the response.
    func request<T: Decodable>(
        _ endpoint: Endpoint,
        headers: [String: String] = [:],
        as type: T.Type = T.self
    ) async throws -> T {
        var urlRequest = try endpoint.urlRequest()

        for (key, value) in headers {
            urlRequest.setValue(value, forHTTPHeaderField: key)
        }

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(
                statusCode: httpResponse.statusCode,
                data: data
            )
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            #if DEBUG
            print("[NetworkClient] Decode failed for \(T.self). Raw JSON: \(String(data: data, encoding: .utf8) ?? "nil")")
            print("[NetworkClient] Decode error: \(error)")
            #endif
            throw APIError.decodingFailed(error)
        }
    }

    /// Perform a request that returns no meaningful body (e.g., PUT /me/tracks).
    func requestVoid(
        _ endpoint: Endpoint,
        headers: [String: String] = [:]
    ) async throws {
        var urlRequest = try endpoint.urlRequest()

        for (key, value) in headers {
            urlRequest.setValue(value, forHTTPHeaderField: key)
        }

        let (_, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(
                statusCode: httpResponse.statusCode,
                data: nil
            )
        }
    }
}
