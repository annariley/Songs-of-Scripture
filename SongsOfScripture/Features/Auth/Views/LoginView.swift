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
        VStack(spacing: AppTheme.paddingLarge) {
            Spacer()

            // App branding
            VStack(spacing: 12) {
                Image(systemName: "music.note.list")
                    .font(.system(size: 72))
                    .foregroundStyle(AppTheme.spotifyGreen)

                Text("Songs of Scripture")
                    .font(.largeTitle.bold())

                Text("Discover music inspired by the Bible")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Login button
            if authViewModel.isLoading {
                ProgressView("Signing in...")
            } else {
                Button(action: startLogin) {
                    HStack(spacing: 12) {
                        Image(systemName: "music.note")
                        Text("Continue with Spotify")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppTheme.spotifyGreen)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                }
                .accessibilityLabel("Sign in with your Spotify account")
            }

            if let error = authViewModel.error {
                Text(error.localizedDescription)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .textSelection(.enabled)
            }

            // Disclaimer
            Text("We'll connect to your Spotify account to help you discover and save songs.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)

            Spacer()
                .frame(height: AppTheme.paddingLarge)
        }
        .padding(.horizontal, AppTheme.paddingLarge)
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
