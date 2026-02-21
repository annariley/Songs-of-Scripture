# Spotify Developer Compliance

## Spotify Developer Terms of Service

Songs of Scripture must comply with the [Spotify Developer Terms](https://developer.spotify.com/terms). Key requirements:

## Required Compliance Items

### 1. Spotify Branding Guidelines

**Must do:**
- [ ] Use official Spotify green (#1DB954) for Spotify-related buttons
- [ ] Use "Spotify" name correctly (capital S, no abbreviation)
- [ ] Display Spotify attribution when showing song data
- [ ] Link to Spotify when displaying track/album/artist info
- [ ] Use "Listen on Spotify" or "Open in Spotify" (approved phrasing)

**Must NOT do:**
- [ ] Don't use "Play on Spotify" (reserved for streaming integrations)
- [ ] Don't modify the Spotify logo
- [ ] Don't imply Spotify endorses the app
- [ ] Don't use Spotify's name in the app name (e.g., NOT "Spotify Bible")

**Attribution text to include:**
```
Music data provided by Spotify. Song content is owned by the respective artists and labels.
```

### 2. Spotify Logo Usage

- Download official assets from [Spotify Design Resources](https://developer.spotify.com/documentation/design)
- Use the Spotify icon (not full logo) in app when referring to Spotify actions
- Minimum clear space around logo: half the height of the logo
- On dark backgrounds: use white or green logo
- On light backgrounds: use black or green logo

### 3. Content Display Requirements

When displaying Spotify content (tracks, albums, artists):
- [ ] Always include a link back to Spotify (URI or web URL)
- [ ] Display album artwork at provided resolution (don't upscale)
- [ ] Include artist name alongside track name
- [ ] Don't cache album artwork for more than 24 hours
- [ ] Don't allow downloading or offline storage of audio content

### 4. Authentication Requirements

- [ ] Users must be able to **disconnect** their Spotify account (sign out)
- [ ] Don't store the Spotify client secret in the iOS app binary
- [ ] Refresh tokens must be stored securely (we use server-side storage ✅)
- [ ] Access tokens must be stored securely (we use Keychain ✅)
- [ ] Implement proper token refresh flow (we do ✅)

### 5. Rate Limiting

Spotify API rate limits are not publicly documented but generally:
- Stay under ~100 requests per minute per user
- Implement exponential backoff on 429 responses
- Cache responses locally to minimize API calls

**Our implementation handles this via:**
- SwiftData cache for song metadata
- Only fetching when cache is stale
- Not making bulk requests

### 6. Scope Usage Justification

We request these scopes:

| Scope | Justification |
|-------|--------------|
| `user-read-email` | Account creation, identifying returning users |
| `user-read-private` | Display user profile (name, avatar) |
| `user-library-read` | Check if songs are already saved |
| `user-library-modify` | Save/remove songs from user's Spotify library |

**Don't request scopes you don't use.** We don't request `streaming`, `playlist-modify-*`, or other scopes unless we add those features.

### 7. Commercial Use

- Spotify's API is **free for non-commercial use**
- If we monetize later (premium features, ads), we may need to apply for **Spotify's Commercial Use** approval
- Current status: **Non-commercial** (free app, no ads, no subscriptions)

### 8. App Registration

- [ ] Register app at [Spotify Developer Dashboard](https://developer.spotify.com/dashboard)
- [ ] Set correct redirect URI: `songsofscripture://spotify-callback`
- [ ] Add app description explaining the use case
- [ ] Upload app icon
- [ ] Request quota extension if expecting >25 users/day during development mode

### 9. Extended Quota Mode

By default, Spotify apps are in **Development Mode** (max 25 users).

To go public:
1. Go to Spotify Developer Dashboard → your app
2. Click **Request Extension**
3. Fill in the questionnaire:
   - App name: Songs of Scripture
   - App description: Bible reading app that helps users discover worship music connected to Scripture
   - What Spotify data do you use: Track search, track metadata, user library
   - How is the data displayed: Song cards with album art, artist name, Spotify link
4. Submit for review (typically 1-2 weeks)

**⚠️ You must do this before App Store launch or only 25 Spotify users can use the app.**

### 10. Content Policy

- [ ] Don't present Spotify content as your own
- [ ] Don't scrape or bulk-download content
- [ ] Don't circumvent geo-restrictions
- [ ] Don't modify or filter content in ways that misrepresent the artist
- [ ] Include age-appropriate content handling (some songs may contain explicit lyrics)
  - Consider adding a "Clean" filter option or explicit content badge

## Implementation Checklist

- [ ] Spotify green (#1DB954) used for all Spotify-related UI elements
- [ ] "Open in Spotify" links on all song cards
- [ ] Spotify attribution in app (Settings/About section)
- [ ] Sign-out functionality clears Spotify session
- [ ] No client secret in iOS binary
- [ ] Tokens stored securely (Keychain + server-side)
- [ ] Rate limiting/caching implemented
- [ ] Extended quota applied for before launch
- [ ] Branding review completed against Spotify guidelines

## Links

- [Spotify Developer Terms](https://developer.spotify.com/terms)
- [Spotify Design Guidelines](https://developer.spotify.com/documentation/design)
- [Spotify Developer Dashboard](https://developer.spotify.com/dashboard)
- [Spotify Branding Assets](https://developer.spotify.com/documentation/design#using-our-logo)
