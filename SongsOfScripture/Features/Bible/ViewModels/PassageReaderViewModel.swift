import Foundation
import Observation

/// ViewModel for reading a Bible passage.
@Observable
@MainActor
final class PassageReaderViewModel {
    private let bibleRepository: BibleRepositoryProtocol
    private let songRepository: SongRepositoryProtocol
    private let recommendationService: RecommendationServiceProtocol

    var passage: Passage?
    var linkedSongs: [PassageSongLink] = []
    var recommendations: [RecommendationScore] = []
    var isLoading = false
    var error: AppError?

    let bookName: String
    let chapterNumber: Int
    let chapterId: Int

    init(
        bookName: String,
        chapterNumber: Int,
        chapterId: Int,
        bibleRepository: BibleRepositoryProtocol,
        songRepository: SongRepositoryProtocol,
        recommendationService: RecommendationServiceProtocol
    ) {
        self.bookName = bookName
        self.chapterNumber = chapterNumber
        self.chapterId = chapterId
        self.bibleRepository = bibleRepository
        self.songRepository = songRepository
        self.recommendationService = recommendationService
    }

    func loadPassage() async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let passageTask = bibleRepository.getPassage(
                bookName: bookName,
                chapterNumber: chapterNumber,
                chapterId: chapterId
            )
            async let songsTask = songRepository.getSongsForChapter(chapterId: chapterId)
            async let recsTask = recommendationService.fetchRecommendations(chapterId: chapterId, limit: 10)

            passage = try await passageTask
            linkedSongs = try await songsTask
            recommendations = try await recsTask
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }
}
