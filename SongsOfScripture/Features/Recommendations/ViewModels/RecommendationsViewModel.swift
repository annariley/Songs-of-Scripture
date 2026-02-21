import Foundation
import Observation

/// ViewModel for displaying recommendations for a chapter.
@Observable
@MainActor
final class RecommendationsViewModel {
    private let recommendationService: RecommendationServiceProtocol

    var recommendations: [RecommendationScore] = []
    var isLoading = false
    var error: AppError?

    let chapterId: Int

    init(chapterId: Int, recommendationService: RecommendationServiceProtocol) {
        self.chapterId = chapterId
        self.recommendationService = recommendationService
    }

    func loadRecommendations() async {
        isLoading = true
        defer { isLoading = false }

        do {
            recommendations = try await recommendationService.fetchRecommendations(
                chapterId: chapterId,
                limit: 20
            )
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }
}
