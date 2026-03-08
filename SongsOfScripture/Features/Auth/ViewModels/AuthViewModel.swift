import Foundation
import Observation
import AuthenticationServices

/// ViewModel for authentication — manages Spotify OAuth, guest auth, and session state.
@Observable
@MainActor
final class AuthViewModel {
    private let supabaseService: SupabaseServiceProtocol
    private let spotifyService: SpotifyServiceProtocol
    private let keychainService: KeychainServiceProtocol

    var isAuthenticated = false
    /// True only when the user has a valid Spotify access token (the 5 test users).
    var isSpotifyConnected = false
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
        // Check for Spotify token → full Spotify user
        if let _ = try? keychainService.loadString(for: KeychainKeys.spotifyAccessToken) {
            do {
                currentUser = try await supabaseService.getCurrentUser()
                isAuthenticated = currentUser != nil
                isSpotifyConnected = isAuthenticated
                return
            } catch {
                // Token expired or invalid
            }
        }

        // Check for guest session
        if let _ = try? keychainService.loadString(for: KeychainKeys.guestSession) {
            isAuthenticated = true
            isSpotifyConnected = false
            return
        }

        isAuthenticated = false
        isSpotifyConnected = false
    }

    // MARK: - Guest Login

    /// Sign in as a guest — no Spotify account needed.
    /// Users can browse passages and play previews, but can't search or save to Spotify.
    func continueAsGuest() {
        do {
            try keychainService.saveString("guest", for: KeychainKeys.guestSession)
        } catch {
            // Non-critical — still allow guest access
        }
        isAuthenticated = true
        isSpotifyConnected = false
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
            isSpotifyConnected = true
        } catch {
            self.error = .auth(Self.userFriendlyMessage(from: error))
        }
    }

    // MARK: - Error Mapping

    /// Maps raw API/network errors into clear, actionable messages for the user.
    private static func userFriendlyMessage(from error: Error) -> String {
        // Network-level errors (no internet, DNS, timeout)
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet:
                return "No internet connection. Please check your Wi-Fi or cellular data and try again."
            case .cannotFindHost, .dnsLookupFailed:
                return "Unable to reach the server. Please check your internet connection and try again."
            case .timedOut:
                return "The request timed out. Please check your connection and try again."
            case .secureConnectionFailed:
                return "Secure connection failed. Please make sure your network is not blocking HTTPS traffic."
            case .cancelled:
                return "Sign-in was cancelled."
            default:
                return "A network error occurred. Please check your connection and try again."
            }
        }

        // API errors from our backend
        if let apiError = error as? APIError {
            switch apiError {
            case .httpError(let statusCode, let data):
                return mapServerError(statusCode: statusCode, data: data)
            case .decodingFailed:
                return "Something went wrong reading the server response. Please try again, or update the app if the issue persists."
            case .unauthorized:
                return "Your session has expired. Please sign in again."
            default:
                return "Something went wrong. Please try again."
            }
        }

        // ASWebAuthenticationSession errors
        let nsError = error as NSError
        if nsError.domain == ASWebAuthenticationSessionErrorDomain {
            switch nsError.code {
            case 1: // canceledLogin
                return "Sign-in was cancelled."
            case 2: // presentationContextNotProvided / presentationContextInvalid
                return "Unable to show the sign-in page. Please try again."
            default:
                return "The sign-in window encountered a problem. Please try again."
            }
        }

        return "Something went wrong. Please try again."
    }

    /// Parses the JSON error body from our Edge Function and returns a user-friendly message.
    private static func mapServerError(statusCode: Int, data: Data?) -> String {
        // Try to parse the structured error from our Edge Function
        var serverError: String?
        var serverDetails: String?
        var spotifyStatus: Int?

        if let data,
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            serverError = json["error"] as? String
            serverDetails = json["details"] as? String
            spotifyStatus = json["status"] as? Int
        }

        // Match known error patterns to friendly messages
        switch (statusCode, serverError, spotifyStatus) {

        // Spotify profile access denied (user not on allowlist)
        case (_, "Failed to fetch Spotify profile", 403):
            return "Your Spotify account isn't authorized for this app yet. Ask the app developer to add your Spotify email in the Spotify Developer Dashboard under User Management."

        // Spotify profile fetch failed for other reasons
        case (_, "Failed to fetch Spotify profile", _):
            return "Couldn't retrieve your Spotify profile. Please make sure your Spotify account is active and try again."

        // Token exchange failed (expired/invalid auth code)
        case (401, "Token exchange failed", _):
            return "The sign-in session expired. Please try signing in again."

        // User creation/session issues
        case (500, "Failed to create user", _):
            if serverDetails?.contains("already been registered") == true {
                return "An account with this email already exists. Please try signing in again — this usually resolves itself."
            }
            return "Couldn't create your account. Please try again later."

        case (500, "Failed to create session", _):
            return "Signed in to Spotify successfully, but couldn't start your app session. Please try again."

        // Generic HTTP status codes
        case (401, _, _):
            return "Your session has expired. Please sign in again."
        case (403, _, _):
            return "Access denied. You may not have permission to use this feature."
        case (429, _, _):
            return "Too many requests. Please wait a moment and try again."
        case (500...599, _, _):
            return "The server is having trouble right now. Please try again in a few minutes."

        default:
            return "Sign-in failed. Please try again."
        }
    }

    // MARK: - Sign Out

    func signOut() async {
        if isSpotifyConnected {
            do {
                try await supabaseService.signOut()
            } catch {
                // Best effort — clear local state regardless
            }
        }
        // Clear all stored tokens
        try? keychainService.delete(for: KeychainKeys.guestSession)
        try? keychainService.delete(for: KeychainKeys.supabaseAccessToken)
        try? keychainService.delete(for: KeychainKeys.supabaseRefreshToken)
        try? keychainService.delete(for: KeychainKeys.spotifyAccessToken)
        try? keychainService.delete(for: KeychainKeys.spotifyTokenExpiry)

        isAuthenticated = false
        isSpotifyConnected = false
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
