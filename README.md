# Songs of Scripture

A Bible reading app integrated with Spotify. Discover music inspired by Scripture, link songs to passages, and save them to your Spotify library.

## Architecture

- **Frontend**: SwiftUI + MVVM + Repository pattern
- **Backend**: Supabase (PostgreSQL, Auth, Edge Functions, RLS)
- **APIs**: Spotify Web API, bible-api.com

## Project Structure

```
SongsOfScripture/
├── App/                    # Entry point, DI container, app state
├── Core/                   # Networking, Security (Keychain), Cache (SwiftData)
├── Features/
│   ├── Auth/               # Spotify OAuth, session management
│   ├── Bible/              # Book list, chapter grid, passage reader
│   ├── Songs/              # Song linking, search, community songs
│   ├── Spotify/            # Spotify API client
│   └── Recommendations/    # Recommendation engine integration
├── Shared/                 # Reusable components, theme, navigation
└── Resources/              # Assets, localization
```

## Setup

1. Clone the repo
2. Open in Xcode 15+
3. Set your Supabase URL and anon key in `AppConfig`
4. Set your Spotify Client ID in `AppConfig`
5. Deploy Edge Functions to Supabase
6. Run the SQL migration in Supabase SQL Editor
7. Build and run on iOS 17+ simulator/device

## Supabase Setup

1. Create a Supabase project
2. Run `Supabase/migrations/001_initial_schema.sql`
3. Deploy Edge Functions:
   - `supabase functions deploy spotify-auth-callback`
   - `supabase functions deploy spotify-token-refresh`
   - `supabase functions deploy compute-recommendations`
4. Set environment secrets:
   - `SPOTIFY_CLIENT_ID`
   - `SPOTIFY_CLIENT_SECRET`
   - `SPOTIFY_REDIRECT_URI`

## Tech Stack

| Layer | Technology |
|-------|-----------|
| UI | SwiftUI |
| Architecture | MVVM + Repository |
| Local Cache | SwiftData |
| Backend | Supabase |
| Database | PostgreSQL |
| Auth | Spotify OAuth + PKCE |
| Security | Keychain + RLS |
| Concurrency | async/await |

## Requirements

- Xcode 15+
- iOS 17+
- Supabase account
- Spotify Developer account
