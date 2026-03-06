import SwiftUI

/// Grid of chapter numbers for a selected book.
@MainActor
struct ChapterListView: View {
    let bookId: Int
    let bookName: String

    @State private var chapters: [BibleChapter] = []

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 5)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(chapters) { chapter in
                    NavigationLink(
                        value: Route.passageReader(
                            chapterId: chapter.id,
                            bookName: bookName,
                            chapterNumber: chapter.chapterNumber
                        )
                    ) {
                        Text("\(chapter.chapterNumber)")
                            .font(.title3.monospacedDigit())
                            .frame(width: 56, height: 56)
                            .background(Color(.tertiarySystemFill))
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Chapter \(chapter.chapterNumber)")
                }
            }
            .padding()
        }
        .navigationTitle(bookName)
        .task {
            let container = DependencyContainer.shared
            do {
                chapters = try await container.bibleRepository.getChapters(bookId: bookId)
            } catch {
                // Will show empty grid
            }
        }
    }
}
