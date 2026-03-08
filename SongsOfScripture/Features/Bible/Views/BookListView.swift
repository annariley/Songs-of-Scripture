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
            ZStack {
                AppTheme.screenBackground.ignoresSafeArea()

                Group {
                    if viewModel.isLoading {
                        ProgressView().tint(AppTheme.sage)
                    } else if let error = viewModel.error {
                        ErrorView(error: error) {
                            Task { await viewModel.loadBooks() }
                        }
                    } else {
                        bookList
                    }
                }
            }
            .navigationTitle("Scripture")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.loadBooks()
            }
        }
    }

    private var bookList: some View {
        ScrollView {
            VStack(spacing: AppTheme.paddingLarge) {
                testamentSection(
                    title: "Old Testament",
                    icon: "tree.fill",
                    color: AppTheme.terracotta,
                    books: viewModel.oldTestamentBooks
                )

                testamentSection(
                    title: "New Testament",
                    icon: "fish.fill",
                    color: AppTheme.pastelBlue,
                    books: viewModel.newTestamentBooks
                )
            }
            .padding(.horizontal, AppTheme.paddingMedium)
            .padding(.vertical, AppTheme.paddingSmall)
        }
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

    private func testamentSection(title: String, icon: String, color: Color, books: [BibleBook]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(AppTheme.subheadlineFont)
                    .foregroundStyle(color)
                Text(title)
                    .font(AppTheme.titleFont)
            }
            .padding(.horizontal, 4)

            // Book grid — 2 columns
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(books) { book in
                    NavigationLink(value: Route.chapterList(bookId: book.id, bookName: book.name)) {
                        BookCard(book: book, accentColor: color)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct BookCard: View {
    let book: BibleBook
    let accentColor: Color

    var body: some View {
        HStack(spacing: 10) {
            Text(book.name)
                .font(AppTheme.captionFont.weight(.medium))
                .foregroundStyle(AppTheme.primaryText)
                .lineLimit(1)

            Spacer(minLength: 0)

            Text("\(book.chapterCount)")
                .font(AppTheme.smallCaptionFont.weight(.semibold))
                .foregroundStyle(accentColor)
                .frame(width: 26, height: 26)
                .background(accentColor.opacity(0.12))
                .clipShape(Circle())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall))
        .shadow(color: AppTheme.shadowLight.color, radius: AppTheme.shadowLight.radius, x: 0, y: 1)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(book.name), \(book.chapterCount) chapters")
    }
}
