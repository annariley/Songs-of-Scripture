import SwiftUI

/// Reusable card displaying a song with album art, title, artist, and Spotify save button.
@MainActor
struct SongCardView: View {
    let song: Song

    var body: some View {
        HStack(spacing: 12) {
            // Album art
            AsyncImage(url: URL(string: song.albumArtUrl ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                    .fill(Color(.tertiarySystemFill))
                    .overlay {
                        Image(systemName: "music.note")
                            .foregroundStyle(.secondary)
                    }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall))

            // Song info
            VStack(alignment: .leading, spacing: 4) {
                Text(song.title)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)

                Text(song.artistName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if let duration = song.formattedDuration {
                    Text(duration)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer()

            // Open in Spotify button
            if let url = song.spotifyWebURL {
                Link(destination: url) {
                    Image(systemName: "arrow.up.right.circle")
                        .font(.title3)
                        .foregroundStyle(AppTheme.spotifyGreen)
                }
                .accessibilityLabel("Open in Spotify")
            }
        }
        .padding(AppTheme.paddingSmall)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .accessibilityElement(children: .combine)
    }
}

/// Dedicated Spotify save/unsave button.
struct SpotifySaveButton: View {
    let isSaved: Bool
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView()
                        .scaleEffect(0.7)
                } else {
                    Image(systemName: isSaved ? "heart.fill" : "heart")
                        .foregroundStyle(isSaved ? AppTheme.spotifyGreen : .secondary)
                }
            }
            .frame(width: 32, height: 32)
        }
        .disabled(isLoading)
        .accessibilityLabel(isSaved ? "Remove from Spotify library" : "Save to Spotify library")
    }
}
