import SwiftUI

/// Browse Bible books grouped by testament.
@MainActor
struct BookListView: View {
    @State private var viewModel: BookListViewModel

    init() {
        let container = DependencyContainer.shared
        _viewModel = State(initialValue: BookListViewModel(bibleRepository: container.bibleRepository))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if let error = viewModel.error {
                    ErrorView(error: error) {
                        Task { await viewModel.loadBooks() }
                    }
                } else {
                    bookList
                }
            }
            .navigationTitle("Scripture")
            .task {
                await viewModel.loadBooks()
            }
        }
    }

    private var bookList: some View {
        List {
            Section("Old Testament") {
                ForEach(viewModel.oldTestamentBooks) { book in
                    NavigationLink(value: Route.chapterList(bookId: book.id, bookName: book.name)) {
                        BookRow(book: book)
                    }
                }
            }

            Section("New Testament") {
                ForEach(viewModel.newTestamentBooks) { book in
                    NavigationLink(value: Route.chapterList(bookId: book.id, bookName: book.name)) {
                        BookRow(book: book)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationDestination(for: Route.self) { route in
            switch route {
            case .chapterList(let bookId, let bookName):
                ChapterListView(bookId: bookId, bookName: bookName)
            case .passageReader(let chapterId, let bookName, let chapterNumber):
                PassageReaderView(chapterId: chapterId, bookName: bookName, chapterNumber: chapterNumber)
            default:
                EmptyView()
            }
        }
    }
}

struct BookRow: View {
    let book: BibleBook

    var body: some View {
        HStack {
            Text(book.name)
                .font(.body)

            Spacer()

            Text("\(book.chapterCount) ch.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(book.name), \(book.chapterCount) chapters")
    }
}
