import SwiftUI

/// Spotify song search and link to passage.
@MainActor
struct SongSearchView: View {
    @State private var viewModel: SongSearchViewModel
    @Environment(\.dismiss) private var dismiss

    init(chapterId: Int, startVerseId: Int, endVerseId: Int) {
        let container = DependencyContainer.shared
        _viewModel = State(initialValue: SongSearchViewModel(
            chapterId: chapterId,
            startVerseId: startVerseId,
            endVerseId: endVerseId,
            spotifyService: container.spotifyService,
            songRepository: container.songRepository
        ))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                resultsList
            }
            .navigationTitle("Search Songs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Error", isPresented: .init(
                get: { viewModel.error != nil },
                set: { if !$0 { viewModel.error = nil } }
            )) {
                Button("OK") { viewModel.error = nil }
            } message: {
                Text(viewModel.error?.localizedDescription ?? "")
            }
            .onChange(of: viewModel.savedSuccessfully) { _, saved in
                if saved { dismiss() }
            }
        }
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search Spotify...", text: $viewModel.searchQuery)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                .onSubmit {
                    Task { await viewModel.search() }
                }

            if viewModel.isSearching {
                ProgressView()
                    .scaleEffect(0.8)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
    }

    private var resultsList: some View {
        List(viewModel.searchResults) { track in
            Button {
                Task { await viewModel.linkSong(track) }
            } label: {
                SpotifyTrackRow(track: track)
            }
            .disabled(viewModel.isSaving)
        }
        .listStyle(.plain)
        .overlay {
            if viewModel.searchResults.isEmpty && !viewModel.isSearching && !viewModel.searchQuery.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchQuery)
            }
        }
    }
}

struct SpotifyTrackRow: View {
    let track: SpotifyTrack

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: track.albumArtURL ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.tertiarySystemFill))
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 4))

            VStack(alignment: .leading, spacing: 2) {
                Text(track.name)
                    .font(.body)
                    .lineLimit(1)

                Text(track.primaryArtistName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "plus.circle")
                .foregroundStyle(AppTheme.spotifyGreen)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(track.name) by \(track.primaryArtistName)")
        .accessibilityHint("Double-tap to link this song to the passage")
    }
}
