import Foundation
import Observation

/// Global observable app state shared across the app.
@Observable
@MainActor
final class AppState {
    static let shared = AppState()

    var isAuthenticated = false
    var currentUser: AuthUser?
    var isLoading = false
    var globalError: AppError?

    private init() {}

    func signOut() {
        isAuthenticated = false
        currentUser = nil
    }
}
