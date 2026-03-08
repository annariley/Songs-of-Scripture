import SwiftUI

/// Reusable card displaying a song with album art, title, artist, preview button, and Spotify link.
@MainActor
struct SongCardView: View {
    let song: Song
    /// Whether the user has Spotify connected (shows library actions).
    var showSpotifyActions: Bool = false

    @State private var audioManager = AudioPreviewManager.shared

    private var isThisPlaying: Bool {
        audioManager.currentTrackId == song.spotifyTrackId
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                // Album art
                AsyncImage(url: URL(string: song.albumArtUrl ?? "")) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                        .fill(AppTheme.pastelBlue.opacity(0.15))
                        .overlay {
                            Image(systemName: "music.note")
                                .foregroundStyle(AppTheme.pastelBlue)
                        }
                }
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall))

                // Song info
                VStack(alignment: .leading, spacing: 3) {
                    Text(song.title)
                        .font(AppTheme.bodyFont.weight(.medium))
                        .lineLimit(1)

                    Text(song.artistName)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(1)

                    if let duration = song.formattedDuration {
                        Text(duration)
                            .font(AppTheme.smallCaptionFont)
                            .foregroundStyle(AppTheme.tertiaryText)
                    }
                }

                Spacer()

                // Preview play button
                InlinePreviewButton(
                    trackId: song.spotifyTrackId,
                    spotifyTrackId: song.spotifyTrackId
                )

                // Open in Spotify
                if let url = song.spotifyWebURL {
                    Link(destination: url) {
                        Image(systemName: "arrow.up.right.circle.fill")
                            .font(AppTheme.title3Font)
                            .foregroundStyle(AppTheme.spotifyGreen)
                    }
                    .accessibilityLabel("Open in Spotify")
                }
            }

            // Spotify embed player when this track is active
            if isThisPlaying {
                ExpandedPreviewPlayer(spotifyTrackId: song.spotifyTrackId)
                    .padding(.top, 8)
            }
        }
        .cardStyle()
        .animation(.easeInOut(duration: 0.2), value: isThisPlaying)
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
                        .tint(AppTheme.terracotta)
                        .scaleEffect(0.7)
                } else {
                    Image(systemName: isSaved ? "heart.fill" : "heart")
                        .foregroundStyle(isSaved ? AppTheme.terracotta : AppTheme.secondaryText)
                }
            }
            .frame(width: 32, height: 32)
        }
        .disabled(isLoading)
        .accessibilityLabel(isSaved ? "Remove from Spotify library" : "Save to Spotify library")
    }
}
