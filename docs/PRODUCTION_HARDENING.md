# Production Hardening Review

Final checklist before shipping Songs of Scripture v1.0 to the App Store.

## Security Audit

### Token Management
- [x] Spotify access tokens stored in Keychain (not UserDefaults)
- [x] Spotify refresh tokens stored server-side only
- [x] Supabase JWT stored in Keychain
- [x] PKCE used for OAuth (prevents code interception)
- [x] CSRF state parameter validated on callback
- [ ] **ACTION**: Verify Keychain access control is set to `.afterFirstUnlockThisDeviceOnly`
- [ ] **ACTION**: Add token expiry validation before every Spotify API call

### Network Security
- [x] All API calls use HTTPS
- [x] No hardcoded secrets in source code
- [ ] **ACTION**: Add certificate pinning for Supabase domain (optional, high security)
- [ ] **ACTION**: Add App Transport Security exceptions only if needed (ideally none)

### Row Level Security
- [x] RLS enabled on all tables
- [x] Users can only read/write their own private data
- [x] Community data (song links) is read-only for other users
- [x] Spotify tokens table has NO client-side policies
- [ ] **ACTION**: Test RLS policies by attempting to read another user's saved songs

### Input Validation
- [ ] **ACTION**: Sanitize user-submitted notes (passage_song_links.note field)
- [ ] **ACTION**: Validate Spotify track IDs format before API calls
- [ ] **ACTION**: Rate-limit song link creation per user (prevent spam)

## Performance

### Network
- [ ] **ACTION**: Implement request timeout (30s default)
- [ ] **ACTION**: Add retry logic with exponential backoff for transient failures
- [ ] **ACTION**: Handle airplane mode gracefully (show cached data)

### Caching
- [x] Bible passages cached in SwiftData (7-day TTL)
- [x] Song metadata cached in SwiftData
- [ ] **ACTION**: Add cache size limit (e.g., 50MB) to prevent unbounded growth
- [ ] **ACTION**: Implement cache eviction (LRU or oldest-first)
- [ ] **ACTION**: Add "Clear Cache" option in settings

### Memory
- [ ] **ACTION**: Profile with Instruments for memory leaks
- [ ] **ACTION**: Verify no retain cycles in ViewModels (use `[weak self]` where needed)
- [ ] **ACTION**: Test with large datasets (1000+ song links per chapter)

### Launch Performance
- [ ] **ACTION**: Measure cold start time (target: <2 seconds)
- [ ] **ACTION**: Defer non-critical initialization
- [ ] **ACTION**: Use `LazyVStack` / `LazyVGrid` for all scrollable lists

## Error Handling

### User-Facing Errors
- [x] Generic error view with retry button
- [x] Auth errors redirect to login
- [ ] **ACTION**: Add specific error messages for common failures:
  - No internet connection
  - Spotify rate limited (429)
  - Session expired
  - Server maintenance

### Crash Prevention
- [ ] **ACTION**: Add nil-coalescing for all optional JSON fields
- [ ] **ACTION**: Wrap all `try` calls in do-catch (no force-try in production)
- [ ] **ACTION**: Handle empty API responses gracefully
- [ ] **ACTION**: Test edge cases: empty search results, no linked songs, missing album art

### Logging & Monitoring
- [ ] **ACTION**: Add structured logging (use `os.Logger`)
- [ ] **ACTION**: Integrate crash reporting (Sentry, Firebase Crashlytics, or native)
- [ ] **ACTION**: Add analytics events for key user actions (optional for v1.0)

## Accessibility

### VoiceOver
- [x] Accessibility labels on interactive elements
- [x] Accessibility hints on complex actions
- [ ] **ACTION**: Full VoiceOver walkthrough of every screen
- [ ] **ACTION**: Verify reading order is logical
- [ ] **ACTION**: Ensure song cards announce: title, artist, and available actions

### Dynamic Type
- [ ] **ACTION**: Test with all Dynamic Type sizes (Accessibility settings)
- [ ] **ACTION**: Verify layouts don't break at largest text size
- [ ] **ACTION**: Use `.font(.body)` and system text styles (not hardcoded sizes)

### Color & Contrast
- [ ] **ACTION**: Test with "Increase Contrast" enabled
- [ ] **ACTION**: Verify Spotify green meets WCAG AA contrast ratio on backgrounds
- [ ] **ACTION**: Test with "Reduce Transparency" enabled

### Motion
- [ ] **ACTION**: Respect "Reduce Motion" preference for animations

## Dark Mode

- [x] App supports dark mode
- [ ] **ACTION**: Visual QA of every screen in both light and dark mode
- [ ] **ACTION**: Verify album art looks good on both backgrounds
- [ ] **ACTION**: Check that status bar style adapts correctly

## Edge Cases

- [ ] **ACTION**: Test fresh install → first launch → login flow
- [ ] **ACTION**: Test sign out → sign back in (different account)
- [ ] **ACTION**: Test with slow network (Network Link Conditioner)
- [ ] **ACTION**: Test with no network (airplane mode)
- [ ] **ACTION**: Test background/foreground transitions during API calls
- [ ] **ACTION**: Test token expiry during active use
- [ ] **ACTION**: Test with Spotify free account (not just premium)
- [ ] **ACTION**: Test very long song titles / artist names (text truncation)
- [ ] **ACTION**: Test passages with unusual formatting (Psalm 119 — 176 verses)

## App Size

- [ ] **ACTION**: Check IPA size (target: <30MB)
- [ ] **ACTION**: Remove unused assets
- [ ] **ACTION**: Enable asset catalog optimization
- [ ] **ACTION**: Verify no debug symbols in release build

## Legal

- [ ] Privacy Policy hosted and accessible via URL
- [ ] Spotify Developer Terms compliance verified (see SPOTIFY_COMPLIANCE.md)
- [ ] Bible text source is public domain (World English Bible ✅)
- [ ] No copyrighted lyrics stored or displayed
- [ ] Open source license for the repo (if public)

## Pre-Launch Infrastructure

- [ ] **ACTION**: Set up Supabase project (production, not development)
- [ ] **ACTION**: Run database migration (001_initial_schema.sql)
- [ ] **ACTION**: Seed bible_books and bible_chapters tables
- [ ] **ACTION**: Deploy all 3 Edge Functions
- [ ] **ACTION**: Set environment secrets in Supabase Dashboard
- [ ] **ACTION**: Register app in Spotify Developer Dashboard
- [ ] **ACTION**: Request Extended Quota Mode from Spotify
- [ ] **ACTION**: Configure redirect URI in Spotify Dashboard
- [ ] **ACTION**: Verify Edge Functions work end-to-end with real Spotify credentials
- [ ] **ACTION**: Set up database backups (Supabase Pro plan recommended)

## Final Sign-Off

- [ ] All unit tests pass
- [ ] All UI tests pass
- [ ] QA on physical device (iPhone)
- [ ] QA on minimum supported iOS version (17.0)
- [ ] Privacy Policy reviewed
- [ ] Spotify compliance reviewed
- [ ] App Store metadata complete
- [ ] TestFlight build tested by at least 3 beta testers
- [ ] No known P0/P1 bugs
- [ ] Ready to submit 🚀
