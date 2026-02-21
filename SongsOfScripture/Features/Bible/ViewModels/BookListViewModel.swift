import Foundation
import Observation

/// ViewModel for the Bible book list.
@Observable
@MainActor
final class BookListViewModel {
    private let bibleRepository: BibleRepositoryProtocol

    var books: [BibleBook] = []
    var isLoading = false
    var error: AppError?

    var oldTestamentBooks: [BibleBook] {
        books.filter { $0.testament == .oldTestament }
    }

    var newTestamentBooks: [BibleBook] {
        books.filter { $0.testament == .newTestament }
    }

    init(bibleRepository: BibleRepositoryProtocol) {
        self.bibleRepository = bibleRepository
    }

    func loadBooks() async {
        isLoading = true
        defer { isLoading = false }

        do {
            books = try await bibleRepository.getBooks()
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }
}
