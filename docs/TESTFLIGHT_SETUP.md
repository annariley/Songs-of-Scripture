# TestFlight Setup Guide

## Prerequisites

- Apple Developer Program membership ($99/year)
- Xcode 15+
- App Store Connect access
- Physical iOS device for testing (recommended)

## Step 1: Create App Store Connect Record

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Click **My Apps** → **+** → **New App**
3. Fill in:
   - **Platform**: iOS
   - **Name**: Songs of Scripture
   - **Primary Language**: English (U.S.)
   - **Bundle ID**: `com.songsofscripture.app` (register in Developer Portal first)
   - **SKU**: `songs-of-scripture-001`
   - **User Access**: Full Access

## Step 2: Configure Xcode Signing

1. Open project in Xcode
2. Select the **SongsOfScripture** target
3. Go to **Signing & Capabilities** tab
4. Check **Automatically manage signing**
5. Select your **Team** (Apple Developer account)
6. Verify Bundle Identifier: `com.songsofscripture.app`

## Step 3: Add Required Capabilities

In **Signing & Capabilities**, add:
- **Associated Domains** (for Spotify callback deep link)
  - `applinks:songsofscripture.app` (if using universal links later)

## Step 4: Configure URL Scheme

1. Go to **Info** tab → **URL Types**
2. Add:
   - **Identifier**: `com.songsofscripture.spotify-callback`
   - **URL Schemes**: `songsofscripture`
   - **Role**: Editor

## Step 5: Set Build and Version Numbers

1. **Version**: `1.0.0` (semantic versioning)
2. **Build**: `1` (increment with each TestFlight upload)

## Step 6: Archive and Upload

```bash
# In Xcode:
# 1. Select "Any iOS Device (arm64)" as build target
# 2. Product → Archive
# 3. When archive completes, click "Distribute App"
# 4. Select "App Store Connect"
# 5. Select "Upload"
# 6. Check all options (bitcode, symbols)
# 7. Click Upload
```

Or via command line:
```bash
xcodebuild -scheme SongsOfScripture \
  -archivePath build/SongsOfScripture.xcarchive \
  archive

xcodebuild -exportArchive \
  -archivePath build/SongsOfScripture.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build/export
```

## Step 7: Configure TestFlight

1. In App Store Connect, go to your app → **TestFlight** tab
2. Wait for build to finish processing (~15-30 min)
3. Click the build → **Manage** compliance (answer encryption questions)
   - Songs of Scripture uses HTTPS (standard encryption) → **Yes, but exempt**
4. Add **Test Information**:
   - Beta App Description: "Bible reading app with Spotify integration"
   - Feedback Email: your email
   - Contact info

## Step 8: Add Beta Testers

### Internal Testing (up to 100 testers)
1. Go to **Internal Testing** → **App Store Connect Users**
2. Add team members by Apple ID

### External Testing (up to 10,000 testers)
1. Create a **New Group** (e.g., "Beta Testers")
2. Add testers by email
3. Submit build for **Beta App Review** (required for external testers)
4. Review typically takes 24-48 hours

## Step 9: Testing Checklist Before Each Build

- [ ] All unit tests pass
- [ ] UI tests pass
- [ ] Spotify login flow works end-to-end
- [ ] Bible passages load correctly
- [ ] Song search returns results
- [ ] Save to Spotify works
- [ ] Sign out clears all data
- [ ] Dark mode renders correctly
- [ ] VoiceOver navigation works
- [ ] No crashes on fresh install
- [ ] No hardcoded test credentials

## Encryption Compliance

Songs of Scripture uses HTTPS for API communication (standard TLS). When asked:
- **Does your app use encryption?** → Yes
- **Does your app qualify for any exemptions?** → Yes
- **Select applicable exemptions** → "Your app uses only standard encryption (HTTPS/TLS)"

No ERN (Encryption Registration Number) required.

## Automatic Build Numbering (Optional)

Add a build phase script to auto-increment:
```bash
#!/bin/bash
buildNumber=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" "${TARGET_BUILD_DIR}/${INFOPLIST_PATH}")
buildNumber=$(($buildNumber + 1))
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $buildNumber" "${TARGET_BUILD_DIR}/${INFOPLIST_PATH}"
```
