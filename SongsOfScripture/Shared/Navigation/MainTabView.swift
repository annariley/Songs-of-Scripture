import SwiftUI

@MainActor
struct MainTabView: View {
    var body: some View {
        TabView {
            BookListView()
                .tabItem {
                    Label("Read", systemImage: "book.fill")
                }

            SongDiscoveryView()
                .tabItem {
                    Label("Discover", systemImage: "music.note.list")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .tint(AppTheme.sage)
    }
}

/// Discover tab — search Spotify for songs and browse by passage.
@MainActor
struct SongDiscoveryView: View {
    @State private var searchQuery = ""
    @State private var searchResults: [SpotifyTrack] = []
    @State private var isSearching = false
    @State private var error: AppError?
    @State private var hasSearched = false
    @Environment(AuthViewModel.self) private var authViewModel

    private let books = BibleBookData.allBooks

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.screenBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Only show search bar for Spotify-connected users
                    if authViewModel.isSpotifyConnected {
                        searchBar
                            .zIndex(1)
                    }

                    if hasSearched && authViewModel.isSpotifyConnected {
                        searchResultsView
                    } else {
                        browseView
                    }
                }
            }
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.inline)
            .copyableErrorAlert($error)
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 12) {
            if hasSearched {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        searchQuery = ""
                        searchResults = []
                        hasSearched = false
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.sage)
                }
                .accessibilityLabel("Back to browse")
            }

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppTheme.sage.opacity(0.5))
                    .font(AppTheme.subheadlineFont)

                TextField("Search songs on Spotify...", text: $searchQuery)
                    .font(AppTheme.bodyFont)
                    .textFieldStyle(.plain)
                    .autocorrectionDisabled()
                    .onSubmit { Task { await search() } }

                if isSearching {
                    ProgressView()
                        .tint(AppTheme.sage)
                        .scaleEffect(0.8)
                } else if !searchQuery.isEmpty {
                    Button {
                        searchQuery = ""
                        if hasSearched {
                            searchResults = []
                            hasSearched = false
                        }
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
        }
        .padding(.horizontal, AppTheme.paddingMedium)
        .padding(.vertical, AppTheme.paddingSmall)
    }

    @State private var audioManager = AudioPreviewManager.shared

    // MARK: - Search Results

    private var searchResultsView: some View {
        Group {
            if !searchResults.isEmpty {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(searchResults) { track in
                            VStack(spacing: 0) {
                                HStack(spacing: 12) {
                                    // Preview button
                                    InlinePreviewButton(
                                        trackId: track.id,
                                        spotifyTrackId: track.id,
                                        size: 32
                                    )

                                    Button {
                                        if let url = URL(string: track.externalUrls.spotify ?? "") {
                                            UIApplication.shared.open(url)
                                        }
                                    } label: {
                                        SpotifyTrackRow(track: track)
                                    }
                                    .buttonStyle(.plain)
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

                            if track.id != searchResults.last?.id {
                                Divider()
                                    .padding(.leading, 76)
                            }
                        }
                    }
                }
            } else if isSearching {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(AppTheme.sage)
                    Text("Searching Spotify...")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ContentUnavailableView.search(text: searchQuery)
            }
        }
    }

    // MARK: - Browse View

    private var browseView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.paddingLarge) {
                // Header text
                Text(authViewModel.isSpotifyConnected
                     ? "Find worship songs, hymns, and music inspired by Scripture."
                     : "Browse Bible passages and listen to song previews linked by the community.")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.horizontal, AppTheme.paddingMedium)
                    .padding(.top, AppTheme.paddingSmall)

                // Suggestions — only for Spotify users
                if authViewModel.isSpotifyConnected {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .foregroundStyle(AppTheme.lavender)
                                .font(AppTheme.subheadlineFont)
                            Text("Try Searching")
                                .font(AppTheme.headlineFont)
                        }
                        .padding(.horizontal, AppTheme.paddingMedium)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(searchSuggestions, id: \.self) { suggestion in
                                    Button {
                                        searchQuery = suggestion
                                        Task { await search() }
                                    } label: {
                                        Text(suggestion)
                                            .font(AppTheme.captionFont.weight(.medium))
                                            .foregroundStyle(AppTheme.primaryText)
                                            .padding(.horizontal, 18)
                                            .padding(.vertical, 12)
                                            .background(AppTheme.cardBackground)
                                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                                            .shadow(color: AppTheme.shadowLight.color, radius: 4, x: 0, y: 1)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, AppTheme.paddingMedium)
                        }
                    }
                }

                // Connect Spotify prompt for guests
                if !authViewModel.isSpotifyConnected {
                    VStack(spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "music.note")
                                .foregroundStyle(AppTheme.terracotta)
                                .font(AppTheme.subheadlineFont)
                            Text("Want to add songs?")
                                .font(AppTheme.headlineFont)
                        }
                        Text("Connect your Spotify account to search and link songs to passages.")
                            .font(AppTheme.captionFont)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppTheme.paddingMedium)
                }

                // Browse by Book
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 6) {
                        Image(systemName: "book.fill")
                            .foregroundStyle(AppTheme.terracotta)
                            .font(AppTheme.subheadlineFont)
                        Text("Browse by Book")
                            .font(AppTheme.headlineFont)
                    }
                    .padding(.horizontal, AppTheme.paddingMedium)

                    LazyVGrid(
                        columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                        spacing: 10
                    ) {
                        ForEach(books.prefix(12)) { book in
                            NavigationLink(value: Route.chapterList(bookId: book.id, bookName: book.name)) {
                                BookCard(
                                    book: book,
                                    accentColor: book.testament == .oldTestament ? AppTheme.terracotta : AppTheme.pastelBlue
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, AppTheme.paddingMedium)
                }
            }
            .padding(.bottom, AppTheme.paddingLarge)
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

    private var searchSuggestions: [String] {
        ["Psalm 23 song", "Amazing Grace", "worship scripture", "How Great Thou Art", "gospel hymn"]
    }

    private func search() async {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }

        hasSearched = true
        isSearching = true
        defer { isSearching = false }

        do {
            let service = DependencyContainer.shared.spotifyService!
            searchResults = try await service.searchTracks(query: query, limit: 20)
        } catch {
            self.error = .api(error as? APIError ?? .serverError(error.localizedDescription))
        }
    }
}
