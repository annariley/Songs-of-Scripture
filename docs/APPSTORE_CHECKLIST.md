# App Store Submission Checklist

## App Store Connect Metadata

### Required Fields

- [ ] **App Name**: Songs of Scripture
- [ ] **Subtitle**: Discover Music Inspired by the Bible (max 30 chars)
- [ ] **Category**: Primary: **Reference** | Secondary: **Music**
- [ ] **Content Rights**: Confirm you have rights to distribute
- [ ] **Age Rating**: Questionnaire completed (likely 4+, no objectionable content)
- [ ] **Price**: Free
- [ ] **Availability**: All territories

### Description (max 4000 chars)

```
Songs of Scripture connects your Bible reading with music. Discover songs 
inspired by the passages you're reading, see what the community has linked, 
and save your favorites directly to Spotify.

FEATURES:
• Read any Bible passage with a clean, distraction-free reader
• Discover community-curated songs linked to Scripture passages
• Search Spotify to find and link songs to your favorite verses
• Save songs directly to your Spotify library with one tap
• Get algorithmically recommended songs based on passage themes
• Beautiful dark mode support

HOW IT WORKS:
1. Sign in with your Spotify account
2. Browse the Bible — Old Testament and New Testament
3. Read any chapter and see songs the community has linked
4. Search Spotify to add your own song connections
5. Save songs you love to your Spotify library

Songs of Scripture is a community-driven app. The more songs you link to 
passages, the better the experience becomes for everyone.

Requires a Spotify account (free or premium).
```

### Keywords (max 100 chars)

```
bible,scripture,worship,spotify,music,christian,songs,verses,psalms,faith
```

### Promotional Text (max 170 chars, editable without new build)

```
Discover the perfect songs for every Bible passage. Link music to Scripture and share with the community.
```

### Support URL

Required. Create a simple landing page or use GitHub Pages:
- `https://annariley.github.io/Songs-of-Scripture/`

### Privacy Policy URL

Required. See `PRIVACY_POLICY.md` for the full policy.
- Host at: `https://annariley.github.io/Songs-of-Scripture/privacy`

### Marketing URL (optional)

Same as support URL or a dedicated landing page.

## Screenshots

See `SCREENSHOT_STRATEGY.md` for detailed device sizes and compositions.

Required device sizes:
- [ ] iPhone 6.7" (iPhone 15 Pro Max) — 1290 × 2796
- [ ] iPhone 6.5" (iPhone 14 Plus) — 1284 × 2778
- [ ] iPhone 5.5" (iPhone 8 Plus) — 1242 × 2208 (only if supporting < iPhone 12)
- [ ] iPad 12.9" (if supporting iPad) — 2048 × 2732

Minimum 3 screenshots, maximum 10 per device size.

## App Icon

- [ ] 1024 × 1024 px App Store icon (no transparency, no rounded corners)
- [ ] Included in `Assets.xcassets` → `AppIcon`
- [ ] Design should feature: Bible/book + music note motif
- [ ] Looks good at small sizes (no fine details)

## Build Requirements

- [ ] Build targets iOS 17.0+
- [ ] No private API usage
- [ ] No deprecated API warnings
- [ ] App launches without crashes
- [ ] All functionality works on latest iOS version
- [ ] No placeholder content (test data, lorem ipsum)

## App Review Guidelines — Key Points

### 1. Spotify Login Requirement
- App Review may test without a Spotify account
- **Provide a demo account** in App Review notes:
  - Username: (create a test Spotify account)
  - Password: (test account password)
- Or clearly explain that Spotify account is required

### 2. Sign in with Apple
- As of 2020, if you offer third-party sign-in, you **may** need to also offer Sign in with Apple
- **Exception**: Apps that exclusively use a company's own login service
- **Our case**: We use Spotify OAuth because the app requires Spotify API access. This is likely exempt, but prepare a justification in review notes.

### 3. Data Collection Disclosure
- App Store Connect → **App Privacy** section
- Disclose all data collected (see Privacy Policy)

### 4. Content Licensing
- We use `bible-api.com` (World English Bible — public domain)
- No licensing issues with Bible text
- Song metadata comes from Spotify API (covered by their Developer Terms)

## App Review Notes (submitted with build)

```
Songs of Scripture requires a Spotify account to function. The app 
integrates with Spotify to search music, link songs to Bible passages, 
and save tracks to the user's library.

Demo Spotify Account:
Email: [your test account email]
Password: [your test account password]

The app uses Spotify login exclusively because all core features require 
Spotify API access. This is consistent with App Store Review Guideline 
4.8 (Sign in with Apple exemption for apps that require a specific 
third-party service).

Bible text is sourced from the World English Bible (public domain) via 
bible-api.com.
```

## Pre-Submission Checklist

- [ ] All metadata fields filled
- [ ] Screenshots uploaded for all required sizes
- [ ] App icon uploaded
- [ ] Privacy policy URL is live and accessible
- [ ] Support URL is live
- [ ] App Review notes include demo credentials
- [ ] Age rating questionnaire completed
- [ ] Content rights confirmed
- [ ] Pricing set to Free
- [ ] Export compliance answered
- [ ] App Privacy disclosures completed
- [ ] Build uploaded and processed
- [ ] Build selected for submission
- [ ] No TestFlight-only features left enabled
- [ ] Analytics/crash reporting configured (optional but recommended)
