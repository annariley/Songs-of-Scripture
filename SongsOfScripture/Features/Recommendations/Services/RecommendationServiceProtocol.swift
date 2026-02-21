import Foundation

/// Protocol for recommendation data access.
protocol RecommendationServiceProtocol: Sendable {
    func fetchRecommendations(chapterId: Int, limit: Int) async throws -> [RecommendationScore]
}

/// Recommendation service backed by Supabase.
final class RecommendationService: RecommendationServiceProtocol {
    private let supabaseService: SupabaseServiceProtocol

    init(supabaseService: SupabaseServiceProtocol) {
        self.supabaseService = supabaseService
    }

    func fetchRecommendations(chapterId: Int, limit: Int = 20) async throws -> [RecommendationScore] {
        try await supabaseService.fetchRecommendations(chapterId: chapterId, limit: limit)
    }
}
