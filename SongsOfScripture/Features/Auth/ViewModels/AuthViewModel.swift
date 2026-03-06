import Foundation
import Observation
import AuthenticationServices

/// ViewModel for authentication — manages Spotify OAuth and session state.
@Observable
@MainActor
final class AuthViewModel {
    private let supabaseService: SupabaseServiceProtocol
    private let spotifyService: SpotifyServiceProtocol
    private let keychainService: KeychainServiceProtocol

    var isAuthenticated = false
    var currentUser: AuthUser?
    var isLoading = false
    var error: AppError?

    // PKCE state (kept in memory during auth flow)
    private var codeVerifier: String?
    private var expectedState: String?

    init(
        supabaseService: SupabaseServiceProtocol,
        spotifyService: SpotifyServiceProtocol,
        keychainService: KeychainServiceProtocol
    ) {
        self.supabaseService = supabaseService
        self.spotifyService = spotifyService
        self.keychainService = keychainService
    }

    // MARK: - Check Existing Session

    func checkExistingSession() async {
        guard let _ = try? keychainService.loadString(for: KeychainKeys.supabaseAccessToken) else {
            isAuthenticated = false
            return
        }

        do {
            currentUser = try await supabaseService.getCurrentUser()
            isAuthenticated = currentUser != nil
        } catch {
            // Token expired or invalid — user needs to re-login
            isAuthenticated = false
        }
    }

    // MARK: - Spotify Login

    /// Returns the URL to open in ASWebAuthenticationSession.
    func startSpotifyLogin() -> URL? {
        let verifier = PKCEHelper.generateCodeVerifier()
        let challenge = PKCEHelper.generateCodeChallenge(from: verifier)
        let state = PKCEHelper.generateState()

        self.codeVerifier = verifier
        self.expectedState = state

        return spotifyService.buildAuthorizationURL(codeChallenge: challenge, state: state)
    }

    /// Handle the callback URL from Spotify OAuth redirect.
    func handleSpotifyCallback(url: URL) async {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let code = components.queryItems?.first(where: { $0.name == "code" })?.value,
              let state = components.queryItems?.first(where: { $0.name == "state" })?.value,
              let codeVerifier = self.codeVerifier,
              state == self.expectedState else {
            error = .auth("Invalid OAuth callback. Please try again.")
            return
        }

        // Clear PKCE state
        self.codeVerifier = nil
        self.expectedState = nil

        isLoading = true
        defer { isLoading = false }

        do {
            // Exchange code for tokens via Edge Function
            let tokenResponse = try await supabaseService.signInWithSpotify(
                code: code,
                codeVerifier: codeVerifier
            )

            // Store tokens in Keychain
            try keychainService.saveString(tokenResponse.supabaseAccessToken, for: KeychainKeys.supabaseAccessToken)
            if let refreshToken = tokenResponse.supabaseRefreshToken {
                try keychainService.saveString(refreshToken, for: KeychainKeys.supabaseRefreshToken)
            }
            try keychainService.saveString(tokenResponse.spotifyAccessToken, for: KeychainKeys.spotifyAccessToken)

            let expiry = Date().addingTimeInterval(TimeInterval(tokenResponse.spotifyExpiresIn))
            try keychainService.saveString(expiry.iso8601String, for: KeychainKeys.spotifyTokenExpiry)

            // Fetch user profile
            currentUser = try await supabaseService.getCurrentUser()
            isAuthenticated = true
        } catch let apiError as APIError {
            switch apiError {
            case .httpError(let statusCode, let data):
                let body = data.flatMap { String(data: $0, encoding: .utf8) } ?? "no body"
                print("[Auth] Server returned \(statusCode): \(body)")
                self.error = .auth("Sign-in failed (\(statusCode)): \(body)")
            case .decodingFailed(let decodingError):
                print("[Auth] Decoding failed: \(decodingError)")
                self.error = .auth("Sign-in failed (decode): \(decodingError)")
            default:
                self.error = .auth("Sign-in failed: \(apiError)")
            }
        } catch {
            self.error = .auth("Sign-in failed: \(error)")
        }
    }

    // MARK: - Sign Out

    func signOut() async {
        do {
            try await supabaseService.signOut()
        } catch {
            // Best effort — clear local state regardless
        }
        isAuthenticated = false
        currentUser = nil
    }

    // MARK: - Token Refresh

    func refreshSpotifyTokenIfNeeded() async throws {
        guard let expiryString = try keychainService.loadString(for: KeychainKeys.spotifyTokenExpiry),
              let expiry = ISO8601DateFormatter().date(from: expiryString) else {
            return
        }

        // Refresh 5 minutes before expiry
        guard Date() > expiry.addingTimeInterval(-300) else { return }

        let response = try await supabaseService.refreshSpotifyToken()
        try keychainService.saveString(response.spotifyAccessToken, for: KeychainKeys.spotifyAccessToken)

        let newExpiry = Date().addingTimeInterval(TimeInterval(response.spotifyExpiresIn))
        try keychainService.saveString(newExpiry.iso8601String, for: KeychainKeys.spotifyTokenExpiry)
    }
}
