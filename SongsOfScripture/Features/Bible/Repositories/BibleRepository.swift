import Foundation
import SwiftData

/// Bible repository with SwiftData caching layer.
@MainActor
final class BibleRepository: BibleRepositoryProtocol {
    private let bibleService: BibleServiceProtocol
    private let cacheManager: CacheManager

    init(bibleService: BibleServiceProtocol, cacheManager: CacheManager) {
        self.bibleService = bibleService
        self.cacheManager = cacheManager
    }

    nonisolated func getBooks() async throws -> [BibleBook] {
        // Books are static data — return hardcoded canonical list
        return BibleBookData.allBooks
    }

    nonisolated func getChapters(bookId: Int) async throws -> [BibleChapter] {
        guard let book = BibleBookData.allBooks.first(where: { $0.id == bookId }) else {
            throw APIError.notFound
        }
        return (1...book.chapterCount).map { chapterNum in
            BibleChapter(
                id: BibleBookData.chapterId(bookId: bookId, chapter: chapterNum),
                bookId: bookId,
                chapterNumber: chapterNum,
                verseCount: 0
            )
        }
    }

    nonisolated func getPassage(bookName: String, chapterNumber: Int, chapterId: Int) async throws -> Passage {
        // Check cache on main actor
        if let cached = await getCachedPassage(chapterId: chapterId), !cached.isStale() {
            let verses = cached.verses.map { v in
                BibleVerse(id: v.verseNumber, chapterId: chapterId, verseNumber: v.verseNumber, text: v.text)
            }
            return Passage(bookName: bookName, chapterNumber: chapterNumber, verses: verses)
        }

        // Fetch from API
        let reference = "\(bookName) \(chapterNumber)"
        let response = try await bibleService.fetchPassageText(reference: reference)

        let verses = response.verses.map { v in
            BibleVerse(id: v.verse, chapterId: chapterId, verseNumber: v.verse, text: v.text)
        }

        // Cache the result
        let cachedVerses = response.verses.map { CachedVerse(verseNumber: $0.verse, text: $0.text) }
        await cachePassage(chapterId: chapterId, bookName: bookName, chapterNumber: chapterNumber, verses: cachedVerses)

        return Passage(bookName: bookName, chapterNumber: chapterNumber, verses: verses)
    }

    // MARK: - Cache Helpers

    private func getCachedPassage(chapterId: Int) -> CachedPassage? {
        let descriptor = FetchDescriptor<CachedPassage>(
            predicate: #Predicate { $0.chapterId == chapterId }
        )
        return try? cacheManager.context.fetch(descriptor).first
    }

    private func cachePassage(chapterId: Int, bookName: String, chapterNumber: Int, verses: [CachedVerse]) {
        // Remove existing cache entry
        if let existing = getCachedPassage(chapterId: chapterId) {
            cacheManager.context.delete(existing)
        }

        let cached = CachedPassage(
            chapterId: chapterId,
            bookName: bookName,
            chapterNumber: chapterNumber,
            verses: verses
        )
        cacheManager.context.insert(cached)
        try? cacheManager.context.save()
    }
}
