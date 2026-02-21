# App Store Screenshot Strategy

## Required Device Sizes

| Device | Resolution | Display Size |
|--------|-----------|-------------|
| iPhone 15 Pro Max | 1290 × 2796 | 6.7" |
| iPhone 14 Plus | 1284 × 2778 | 6.5" (can reuse 6.7") |
| iPhone 8 Plus | 1242 × 2208 | 5.5" (optional, only if supporting iOS <16) |
| iPad Pro 12.9" | 2048 × 2732 | 12.9" (if supporting iPad) |

**Minimum**: 6.7" and 6.5" sizes. App Store Connect allows reusing the 6.7" screenshots for 6.5".

## Screenshot Compositions (Recommended 6)

### Screenshot 1: Hero — Login Screen
**Message**: "Connect Your Faith & Music"
- Show the login screen with Spotify branding
- Clean, welcoming first impression
- Caption overlay: **"Discover songs for every passage"**

### Screenshot 2: Bible Book List
**Message**: "Read the Bible"
- Show the book list grouped by Old/New Testament
- Highlight the clean, organized UI
- Caption overlay: **"Browse all 66 books"**

### Screenshot 3: Passage Reader
**Message**: "Read Scripture Beautifully"
- Show a well-known passage (e.g., Psalm 23 or John 3)
- Clean verse layout with verse numbers
- Caption overlay: **"A distraction-free reading experience"**

### Screenshot 4: Community Songs
**Message**: "Discover Music for Each Passage"
- Show a passage with community-linked song cards below
- Album art visible, Spotify green accents
- Caption overlay: **"See what songs the community linked"**

### Screenshot 5: Song Search
**Message**: "Link Songs from Spotify"
- Show the Spotify search interface with results
- Show a few recognizable worship songs in results
- Caption overlay: **"Search and link your favorite songs"**

### Screenshot 6: Dark Mode
**Message**: "Beautiful Day & Night"
- Show the passage reader in dark mode
- Demonstrates polish and accessibility
- Caption overlay: **"Full dark mode support"**

## Design Guidelines

### Typography
- Use **SF Pro Display** (system font) for caption overlays
- Title: 48-56pt bold
- Subtitle: 24-28pt regular
- White text on colored gradient, or dark text on light bg

### Color Palette for Frames
- Primary: Soft gold/amber (#F4C542) — warmth, faith
- Secondary: Deep navy (#1A1A2E) — sophistication
- Accent: Spotify green (#1DB954) — for Spotify-focused screenshots
- Background: Gradient from primary to secondary

### Layout
- Device frame (iPhone 15 Pro mockup)
- Caption text above or below the device
- 40px padding from edges
- Consistent alignment across all screenshots

### Tools
- **Figma** — free, excellent for screenshot frames
- **Screenshots Pro** — Mac app for App Store screenshots
- **Rotato** — 3D device mockups
- **LaunchMatic** — automated screenshot generator

## Process

1. Run the app in Simulator (iPhone 15 Pro Max)
2. Navigate to each screen state
3. Take screenshots: `Cmd + S` in Simulator
4. Import into Figma/design tool
5. Add device frame + caption text + background
6. Export at exact required resolution
7. Upload to App Store Connect

## Screenshot Capture Commands

```bash
# Take screenshot from Simulator via CLI
xcrun simctl io booted screenshot ~/Desktop/screenshot1.png

# Or use Xcode: Debug → Simulate Screenshot
```

## Localization (Future)

If localizing the app later, prepare screenshot sets for:
- English (primary)
- Spanish (largest secondary market for faith apps)
- Portuguese
- Korean

## App Preview Video (Optional)

A 15-30 second video showing:
1. Login with Spotify (2s)
2. Browse books → select chapter (3s)
3. Read passage (3s)
4. Scroll to see community songs (3s)
5. Search and link a song (4s)
6. Save to Spotify (2s)

Resolution: Same as screenshot size. Must use device screen recording only.
