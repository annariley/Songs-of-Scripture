import Testing
@testable import SongsOfScripture

@Suite("SpotifyService Tests")
struct SpotifyServiceTests {

    @Test("Build authorization URL includes all required parameters")
    func authURLContainsParams() {
        let keychain = MockKeychainService()
        let service = SpotifyService(keychainService: keychain)

        let url = service.buildAuthorizationURL(codeChallenge: "test_challenge", state: "test_state")

        #expect(url != nil)
        let urlString = url!.absoluteString
        #expect(urlString.contains("response_type=code"))
        #expect(urlString.contains("code_challenge=test_challenge"))
        #expect(urlString.contains("code_challenge_method=S256"))
        #expect(urlString.contains("state=test_state"))
        #expect(urlString.contains("scope="))
    }

    @Test("Spotify headers throw when no token")
    func noTokenThrows() async {
        let keychain = MockKeychainService()
        let service = SpotifyService(keychainService: keychain)

        do {
            _ = try await service.searchTracks(query: "test", limit: 1)
            Issue.record("Expected unauthorized error")
        } catch {
            #expect(error is APIError)
        }
    }
}

@Suite("PKCEHelper Tests")
struct PKCEHelperTests {

    @Test("Code verifier is correct length")
    func verifierLength() {
        let verifier = PKCEHelper.generateCodeVerifier()
        #expect(verifier.count >= 43)
        #expect(verifier.count <= 128)
    }

    @Test("Code challenge is different from verifier")
    func challengeDiffers() {
        let verifier = PKCEHelper.generateCodeVerifier()
        let challenge = PKCEHelper.generateCodeChallenge(from: verifier)
        #expect(verifier != challenge)
    }

    @Test("Same verifier produces same challenge")
    func deterministicChallenge() {
        let verifier = "test_verifier_12345"
        let c1 = PKCEHelper.generateCodeChallenge(from: verifier)
        let c2 = PKCEHelper.generateCodeChallenge(from: verifier)
        #expect(c1 == c2)
    }

    @Test("State is unique UUID format")
    func stateIsUUID() {
        let s1 = PKCEHelper.generateState()
        let s2 = PKCEHelper.generateState()
        #expect(s1 != s2)
        #expect(UUID(uuidString: s1) != nil)
    }
}
