import SwiftUI

/// Spotify song search and link to passage.
@MainActor
struct SongSearchView: View {
    @State private var viewModel: SongSearchViewModel
    @State private var audioManager = AudioPreviewManager.shared
    @Environment(\.dismiss) private var dismiss

    /// Full initializer with all options.
    init(
        chapterId: Int,
        initialQuery: String = "",
        canLink: Bool = true
    ) {
        let container = DependencyContainer.shared
        _viewModel = State(initialValue: SongSearchViewModel(
            chapterId: chapterId,
            initialQuery: initialQuery,
            canLink: canLink,
            spotifyService: container.spotifyService,
            songRepository: container.songRepository
        ))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.screenBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    searchBar
                    resultsList
                }
            }
            .navigationTitle(viewModel.canLink ? "Link a Song" : "Songs for this Passage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppTheme.sage)
                }
            }
            .copyableErrorAlert($viewModel.error)
            .onChange(of: viewModel.savedSuccessfully) { _, saved in
                if saved { dismiss() }
            }
            .task {
                await viewModel.searchIfNeeded()
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.sage.opacity(0.5))
                .font(AppTheme.subheadlineFont)

            TextField("Search songs on Spotify...", text: $viewModel.searchQuery)
                .font(AppTheme.bodyFont)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                .onSubmit {
                    Task { await viewModel.search() }
                }

            if viewModel.isSearching {
                ProgressView()
                    .tint(AppTheme.sage)
                    .scaleEffect(0.8)
            } else if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall))
        .padding(.horizontal, AppTheme.paddingMedium)
        .padding(.vertical, AppTheme.paddingSmall)
    }

    private var resultsList: some View {
        Group {
            if !viewModel.searchResults.isEmpty {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(viewModel.searchResults) { track in
                            VStack(spacing: 0) {
                                HStack(spacing: 12) {
                                    // Preview button — all users can listen
                                    InlinePreviewButton(
                                        trackId: track.id,
                                        spotifyTrackId: track.id,
                                        size: 32
                                    )

                                    // Track info — tappable to open Spotify
                                    Button {
                                        if let url = URL(string: track.externalUrls.spotify ?? "") {
                                            UIApplication.shared.open(url)
                                        }
                                    } label: {
                                        SpotifyTrackRow(track: track, showLinkButton: viewModel.canLink)
                                    }
                                    .buttonStyle(.plain)

                                    // Link button — only for Spotify users
                                    if viewModel.canLink {
                                        Button {
                                            Task { await viewModel.linkSong(track) }
                                        } label: {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.title2)
                                                .foregroundStyle(AppTheme.sage)
                                        }
                                        .disabled(viewModel.isSaving)
                                        .accessibilityLabel("Link \(track.name) to passage")
                                    }
                                }
                                .padding(.horizontal, AppTheme.paddingMedium)
                                .padding(.vertical, 10)

                                // Spotify embed player
                                if audioManager.isActive(trackId: track.id) {
                                    ExpandedPreviewPlayer(spotifyTrackId: track.id)
                                        .padding(.horizontal, AppTheme.paddingMedium)
                                        .padding(.bottom, 10)
                                }
                            }
                            .animation(.easeInOut(duration: 0.2), value: audioManager.currentTrackId)

                            if track.id != viewModel.searchResults.last?.id {
                                Divider()
                                    .padding(.leading, 76)
                            }
                        }
                    }
                }
            } else if viewModel.isSearching {
                VStack(spacing: 12) {
                    ProgressView().tint(AppTheme.sage)
                    Text("Searching Spotify...")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !viewModel.searchQuery.isEmpty && !viewModel.isSearching {
                ContentUnavailableView.search(text: viewModel.searchQuery)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "music.magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundStyle(AppTheme.sage.opacity(0.4))
                    Text("Search for songs to discover music for this passage")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            }
        }
    }
}

struct SpotifyTrackRow: View {
    let track: SpotifyTrack
    var showLinkButton: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            AsyncImage(url: URL(string: track.albumArtURL ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                RoundedRectangle(cornerRadius: 6)
                    .fill(AppTheme.pastelBlue.opacity(0.15))
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 2) {
                Text(track.name)
                    .font(AppTheme.bodyFont)
                    .lineLimit(1)

                Text(track.primaryArtistName)
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }

            Spacer()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(track.name) by \(track.primaryArtistName)")
    }
}
