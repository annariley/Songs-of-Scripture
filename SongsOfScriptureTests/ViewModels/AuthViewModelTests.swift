import Testing
@testable import SongsOfScripture

@Suite("AuthViewModel Tests")
struct AuthViewModelTests {

    @Test("Initial state is not authenticated")
    @MainActor
    func initialState() {
        let vm = makeViewModel()
        #expect(vm.isAuthenticated == false)
        #expect(vm.currentUser == nil)
        #expect(vm.isLoading == false)
        #expect(vm.error == nil)
    }

    @Test("Check existing session with no token returns unauthenticated")
    @MainActor
    func checkSessionNoToken() async {
        let vm = makeViewModel()
        await vm.checkExistingSession()
        #expect(vm.isAuthenticated == false)
    }

    @Test("Check existing session with valid token returns authenticated")
    @MainActor
    func checkSessionWithToken() async {
        let keychain = MockKeychainService()
        try! keychain.saveString("valid_token", for: KeychainKeys.supabaseAccessToken)

        let supabase = MockSupabaseService()
        supabase.mockUser = AuthUser(id: "user-1", displayName: "Test")

        let vm = makeViewModel(keychain: keychain, supabase: supabase)
        await vm.checkExistingSession()

        #expect(vm.isAuthenticated == true)
        #expect(vm.currentUser?.id == "user-1")
    }

    @Test("Start Spotify login returns valid URL")
    @MainActor
    func startLoginReturnsURL() {
        let vm = makeViewModel()
        let url = vm.startSpotifyLogin()
        #expect(url != nil)
    }

    @Test("Sign out clears authentication state")
    @MainActor
    func signOutClearsState() async {
        let keychain = MockKeychainService()
        try! keychain.saveString("token", for: KeychainKeys.supabaseAccessToken)

        let supabase = MockSupabaseService()
        supabase.mockUser = AuthUser(id: "user-1")

        let vm = makeViewModel(keychain: keychain, supabase: supabase)
        await vm.checkExistingSession()
        #expect(vm.isAuthenticated == true)

        await vm.signOut()
        #expect(vm.isAuthenticated == false)
        #expect(vm.currentUser == nil)
    }

    // MARK: - Helpers

    @MainActor
    private func makeViewModel(
        keychain: MockKeychainService = MockKeychainService(),
        supabase: MockSupabaseService = MockSupabaseService(),
        spotify: MockSpotifyService = MockSpotifyService()
    ) -> AuthViewModel {
        AuthViewModel(
            supabaseService: supabase,
            spotifyService: spotify,
            keychainService: keychain
        )
    }
}
