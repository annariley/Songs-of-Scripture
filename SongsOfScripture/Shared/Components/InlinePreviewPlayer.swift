import SwiftUI
import WebKit

/// Compact Spotify embed player — uses WKWebView to load the official Spotify embed.
/// Provides 30-second preview for everyone, full playback for logged-in Spotify Premium users.
/// No API key or auth required.
@MainActor
struct SpotifyEmbedPlayer: UIViewRepresentable {
    let spotifyTrackId: String
    let height: CGFloat

    init(spotifyTrackId: String, height: CGFloat = 80) {
        self.spotifyTrackId = spotifyTrackId
        self.height = height
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard let url = AudioPreviewManager.embedURL(for: spotifyTrackId) else { return }

        // Only reload if the URL changed
        if webView.url != url {
            let request = URLRequest(url: url)
            webView.load(request)
        }
    }
}

/// Play button that toggles the Spotify embed player inline.
@MainActor
struct InlinePreviewButton: View {
    let trackId: String
    let spotifyTrackId: String
    let size: CGFloat

    @State private var audioManager = AudioPreviewManager.shared

    init(trackId: String, spotifyTrackId: String, size: CGFloat = 36) {
        self.trackId = trackId
        self.spotifyTrackId = spotifyTrackId
        self.size = size
    }

    private var isActive: Bool {
        audioManager.isActive(trackId: trackId)
    }

    var body: some View {
        Button {
            audioManager.setActive(trackId: trackId)
        } label: {
            ZStack {
                Circle()
                    .fill(isActive ? AppTheme.sage : AppTheme.sage.opacity(0.1))
                    .frame(width: size, height: size)

                Image(systemName: isActive ? "pause.fill" : "play.fill")
                    .font(.system(size: size * 0.35, weight: .semibold))
                    .foregroundStyle(isActive ? .white : AppTheme.sage)
                    .offset(x: isActive ? 0 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isActive ? "Hide preview" : "Play 30-second preview")
    }
}

/// Expanded Spotify embed that appears below the song card when active.
@MainActor
struct ExpandedPreviewPlayer: View {
    let spotifyTrackId: String

    var body: some View {
        SpotifyEmbedPlayer(spotifyTrackId: spotifyTrackId, height: 80)
            .frame(height: 80)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall))
            .transition(.opacity.combined(with: .move(edge: .top)))
    }
}
