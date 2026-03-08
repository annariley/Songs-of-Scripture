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

        // Load passage text independently — this should always succeed
        do {
            passage = try await bibleRepository.getPassage(
                bookName: bookName,
                chapterNumber: chapterNumber,
                chapterId: chapterId
            )
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
            return
        }

        // Load linked songs and recommendations — these may fail if no data exists yet
        async let songsTask: () = loadLinkedSongs()
        async let recsTask: () = loadRecommendations()
        _ = await (songsTask, recsTask)
    }

    func reloadLinkedSongs() async {
        await loadLinkedSongs()
    }

    private func loadLinkedSongs() async {
        do {
            linkedSongs = try await songRepository.getSongsForChapter(chapterId: chapterId)
        } catch {
            // No linked songs yet — not a critical error
            linkedSongs = []
        }
    }

    private func loadRecommendations() async {
        do {
            recommendations = try await recommendationService.fetchRecommendations(chapterId: chapterId, limit: 10)
        } catch {
            // No recommendations yet — not a critical error
            recommendations = []
        }
    }
}
