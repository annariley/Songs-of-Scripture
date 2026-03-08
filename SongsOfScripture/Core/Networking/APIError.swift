import Foundation

/// Unified error types for all API interactions.
enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int, data: Data?)
    case decodingFailed(Error)
    case unauthorized
    case notFound
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL was invalid."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .httpError(let statusCode, let data):
            let body = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
            if body.isEmpty {
                return "Request failed with status code \(statusCode)."
            }
            return "Request failed (\(statusCode)): \(body)"
        case .decodingFailed(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .unauthorized:
            return "You are not authorized. Please sign in again."
        case .notFound:
            return "The requested resource was not found."
        case .serverError(let message):
            return "Server error: \(message)"
        }
    }

    var isUnauthorized: Bool {
        if case .httpError(let code, _) = self, code == 401 { return true }
        if case .unauthorized = self { return true }
        return false
    }
}

/// App-level error wrapper for UI display.
enum AppError: LocalizedError, Identifiable {
    case api(APIError)
    case auth(String)
    case cache(String)
    case unknown(String)

    var id: String { localizedDescription }

    var errorDescription: String? {
        switch self {
        case .api(let error): return error.localizedDescription
        case .auth(let message): return message
        case .cache(let message): return "Cache error: \(message)"
        case .unknown(let message): return message
        }
    }
}
