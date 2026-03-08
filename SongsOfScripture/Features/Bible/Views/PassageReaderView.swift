import SwiftUI

/// Full chapter passage reader with linked songs and recommendations.
@MainActor
struct PassageReaderView: View {
    let chapterId: Int
    let bookName: String
    let chapterNumber: Int

    @State private var viewModel: PassageReaderViewModel
    @Environment(AuthViewModel.self) private var authViewModel

    @State private var showingSongSearch = false
    @State private var showingFindSongs = false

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

                    // Song action buttons
                    songActionButtons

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
        .sheet(isPresented: $showingSongSearch) {
            SongSearchView(
                chapterId: chapterId,
                canLink: true
            )
        }
        .sheet(isPresented: $showingFindSongs) {
            SongSearchView(
                chapterId: chapterId,
                initialQuery: "\(bookName) \(chapterNumber) song",
                canLink: authViewModel.isSpotifyConnected
            )
        }
        .onChange(of: showingSongSearch) { _, isShowing in
            if !isShowing { Task { await viewModel.reloadLinkedSongs() } }
        }
        .onChange(of: showingFindSongs) { _, isShowing in
            if !isShowing { Task { await viewModel.reloadLinkedSongs() } }
        }
    }

    // MARK: - Passage Text

    private func passageContent(_ passage: Passage) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(passage.verses, id: \.verseNumber) { verse in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(verse.verseNumber)")
                        .font(AppTheme.smallCaptionFont.weight(.bold))
                        .foregroundStyle(AppTheme.terracotta.opacity(0.7))
                        .frame(width: 24, alignment: .trailing)

                    Text(verse.text ?? "")
                        .font(AppTheme.bodyFont)
                        .lineSpacing(4)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Song Action Buttons

    private var songActionButtons: some View {
        HStack(spacing: 12) {
            // Find Songs — available for all users
            Button {
                showingFindSongs = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "music.magnifyingglass")
                    Text("Find Songs")
                }
                .font(AppTheme.captionFont.weight(.semibold))
                .secondaryButtonStyle(color: AppTheme.lavender)
            }
            .accessibilityHint("Search Spotify for songs about \(bookName) \(chapterNumber)")

            // Link a Song — Spotify users only
            if authViewModel.isSpotifyConnected {
                Button {
                    showingSongSearch = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                        Text("Link a Song")
                    }
                    .font(AppTheme.captionFont.weight(.semibold))
                    .secondaryButtonStyle(color: AppTheme.sage)
                }
                .accessibilityHint("Search and link a song to this passage")
            }
        }
    }

    // MARK: - Linked Songs

    private var songsSection: some View {
        Group {
            if !viewModel.linkedSongs.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Community Songs")
                            .font(AppTheme.headlineFont)
                        Spacer()
                        Text("\(viewModel.linkedSongs.count)")
                            .tagStyle(color: AppTheme.lavender)
                    }

                    ForEach(viewModel.linkedSongs, id: \.songId) { link in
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
                        .font(AppTheme.headlineFont)

                    ForEach(viewModel.recommendations) { rec in
                        if let song = rec.song {
                            VStack(alignment: .leading, spacing: 4) {
                                SongCardView(song: song)
                                if let reasons = rec.matchReasons {
                                    Text(reasons.summary)
                                        .font(AppTheme.smallCaptionFont)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
