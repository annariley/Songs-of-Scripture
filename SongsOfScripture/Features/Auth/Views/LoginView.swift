import SwiftUI
import AuthenticationServices

/// Provides the presentation anchor for ASWebAuthenticationSession.
final class WebAuthContextProvider: NSObject, ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first else {
            return ASPresentationAnchor()
        }
        return window
    }
}

/// Login screen with Spotify OAuth button.
@MainActor
struct LoginView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @State private var webAuthSession: ASWebAuthenticationSession?
    private let contextProvider = WebAuthContextProvider()

    var body: some View {
        ZStack {
            // Soft gradient background
            LinearGradient(
                colors: [
                    AppTheme.sage.opacity(0.08),
                    AppTheme.pastelBlue.opacity(0.06),
                    AppTheme.lavender.opacity(0.04),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // App branding
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.sage.opacity(0.12))
                            .frame(width: 120, height: 120)

                        Image(systemName: "text.book.closed.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(AppTheme.sage)
                    }

                    Text("Songs of\nScripture")
                        .font(AppTheme.displayFont)
                        .multilineTextAlignment(.center)

                    Text("Discover music inspired by the Bible")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.secondaryText)
                }

                Spacer()
                Spacer()

                // Login section
                VStack(spacing: AppTheme.paddingMedium) {
                    if authViewModel.isLoading {
                        ProgressView()
                            .tint(AppTheme.sage)
                            .scaleEffect(1.1)
                        Text("Connecting to Spotify...")
                            .font(AppTheme.captionFont)
                            .foregroundStyle(AppTheme.secondaryText)
                    } else {
                        // Primary: Guest access for everyone
                        Button(action: { authViewModel.continueAsGuest() }) {
                            HStack(spacing: 10) {
                                Image(systemName: "book.fill")
                                    .font(AppTheme.bodyFont.weight(.medium))
                                Text("Continue as Guest")
                            }
                            .primaryButtonStyle(color: AppTheme.sage)
                        }
                        .accessibilityLabel("Continue without Spotify")

                        // Divider
                        HStack {
                            Rectangle()
                                .fill(AppTheme.secondaryText.opacity(0.2))
                                .frame(height: 1)
                            Text("or")
                                .font(AppTheme.smallCaptionFont)
                                .foregroundStyle(AppTheme.tertiaryText)
                            Rectangle()
                                .fill(AppTheme.secondaryText.opacity(0.2))
                                .frame(height: 1)
                        }

                        // Secondary: Spotify for test users
                        Button(action: startLogin) {
                            HStack(spacing: 10) {
                                Image(systemName: "music.note")
                                    .font(AppTheme.bodyFont.weight(.medium))
                                Text("Sign in with Spotify")
                            }
                            .secondaryButtonStyle(color: AppTheme.terracotta)
                        }
                        .accessibilityLabel("Sign in with your Spotify account")
                    }

                    if let error = authViewModel.error {
                        VStack(spacing: 8) {
                            Text(error.localizedDescription)
                                .font(AppTheme.smallCaptionFont)
                                .foregroundStyle(AppTheme.error)
                                .multilineTextAlignment(.center)
                                .textSelection(.enabled)

                            Button {
                                UIPasteboard.general.string = error.localizedDescription
                            } label: {
                                Label("Copy Error", systemImage: "doc.on.doc")
                                    .font(AppTheme.smallCaptionFont)
                            }
                            .buttonStyle(.bordered)
                            .tint(AppTheme.terracotta)
                            .controlSize(.small)
                        }
                        .padding(.top, 4)
                    }

                    Text("Sign in with Spotify to search, link songs,\nand save to your library. Or browse as a guest\nto read Scripture and listen to previews.")
                        .font(AppTheme.smallCaptionFont)
                        .foregroundStyle(AppTheme.tertiaryText)
                        .multilineTextAlignment(.center)
                }

                Spacer()
                    .frame(height: AppTheme.paddingXLarge)
            }
            .padding(.horizontal, AppTheme.paddingLarge)
        }
    }

    private func startLogin() {
        guard let url = authViewModel.startSpotifyLogin() else {
            authViewModel.error = .auth("Failed to build Spotify login URL. Check your Client ID.")
            return
        }

        let session = ASWebAuthenticationSession(
            url: url,
            callbackURLScheme: "songsofscripture"
        ) { callbackURL, error in
            if let error {
                if (error as NSError).code == ASWebAuthenticationSessionError.canceledLogin.rawValue {
                    // User dismissed — not an error
                    return
                }
                Task { @MainActor in
                    authViewModel.error = .auth("Login failed: \(error.localizedDescription)")
                }
                return
            }
            if let callbackURL {
                Task { @MainActor in
                    await authViewModel.handleSpotifyCallback(url: callbackURL)
                }
            }
        }
        session.prefersEphemeralWebBrowserSession = false
        session.presentationContextProvider = contextProvider

        // Keep a strong reference so the session isn't deallocated
        self.webAuthSession = session

        if !session.start() {
            authViewModel.error = .auth("Could not start authentication session.")
        }
    }
}
