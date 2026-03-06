import SwiftUI

/// Full chapter passage reader with linked songs and recommendations.
@MainActor
struct PassageReaderView: View {
    let chapterId: Int
    let bookName: String
    let chapterNumber: Int

    @State private var viewModel: PassageReaderViewModel

    init(chapterId: Int, bookName: String, chapterNumber: Int) {
        self.chapterId = chapterId
        self.bookName = bookName
        self.chapterNumber = chapterNumber

        let container = DependencyContainer.shared
        _viewModel = State(initialValue: PassageReaderViewModel(
            bookName: bookName,
            chapterNumber: chapterNumber,
            chapterId: chapterId,
            bibleRepository: container.bibleRepository,
            songRepository: container.songRepository,
            recommendationService: container.recommendationService
        ))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.paddingLarge) {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, alignment: .center)
                } else if let passage = viewModel.passage {
                    passageContent(passage)
                    songsSection
                    recommendationsSection
                }
            }
            .padding()
        }
        .navigationTitle("\(bookName) \(chapterNumber)")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadPassage()
        }
    }

    // MARK: - Passage Text

    private func passageContent(_ passage: Passage) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(passage.verses, id: \.verseNumber) { verse in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(verse.verseNumber)")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                        .frame(width: 24, alignment: .trailing)

                    Text(verse.text ?? "")
                        .font(.body)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Linked Songs

    private var songsSection: some View {
        Group {
            if !viewModel.linkedSongs.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Community Songs")
                            .font(.headline)
                        Spacer()
                        Text("\(viewModel.linkedSongs.count)")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color(.tertiarySystemFill))
                            .clipShape(Capsule())
                    }

                    ForEach(viewModel.linkedSongs) { link in
                        if let song = link.song {
                            SongCardView(song: song)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Recommendations

    private var recommendationsSection: some View {
        Group {
            if !viewModel.recommendations.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recommended Songs")
                        .font(.headline)

                    ForEach(viewModel.recommendations) { rec in
                        if let song = rec.song {
                            VStack(alignment: .leading, spacing: 4) {
                                SongCardView(song: song)
                                if let reasons = rec.matchReasons {
                                    Text(reasons.summary)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
