import SwiftUI

/// User profile screen.
@MainActor
struct ProfileView: View {
    @Environment(AuthViewModel.self) private var authViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.screenBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AppTheme.paddingLarge) {
                        if authViewModel.isSpotifyConnected, let user = authViewModel.currentUser {
                            // Spotify-connected profile
                            spotifyProfileSection(user: user)
                        } else {
                            // Guest profile
                            guestProfileSection
                        }

                        // Info cards
                        VStack(spacing: 10) {
                            profileRow(icon: "info.circle", title: "Version 1.0", color: AppTheme.pastelBlue)
                            profileRow(icon: "text.book.closed.fill", title: "Songs of Scripture", color: AppTheme.sage)
                        }
                        .padding(.horizontal, AppTheme.paddingMedium)

                        // Sign out
                        Button {
                            Task { await authViewModel.signOut() }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Sign Out")
                            }
                            .font(AppTheme.bodyFont.weight(.medium))
                            .foregroundStyle(AppTheme.terracotta)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(AppTheme.terracotta.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                        }
                        .padding(.horizontal, AppTheme.paddingMedium)

                        Spacer()
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Spotify Profile

    private func spotifyProfileSection(user: AuthUser) -> some View {
        VStack(spacing: 14) {
            AsyncImage(url: URL(string: user.avatarUrl ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Circle()
                    .fill(AppTheme.sage.opacity(0.12))
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(AppTheme.sage)
                    }
            }
            .frame(width: 80, height: 80)
            .clipShape(Circle())

            VStack(spacing: 4) {
                Text(user.displayName ?? "Spotify User")
                    .font(AppTheme.titleFont)

                if let spotifyId = user.spotifyUserId {
                    Text("@\(spotifyId)")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.secondaryText)
                }

                HStack(spacing: 4) {
                    Circle()
                        .fill(AppTheme.spotifyGreen)
                        .frame(width: 8, height: 8)
                    Text("Spotify Connected")
                        .font(AppTheme.smallCaptionFont)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.paddingLarge)
    }

    // MARK: - Guest Profile

    private var guestProfileSection: some View {
        VStack(spacing: 14) {
            Circle()
                .fill(AppTheme.lavender.opacity(0.12))
                .overlay {
                    Image(systemName: "person.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(AppTheme.lavender)
                }
                .frame(width: 80, height: 80)

            VStack(spacing: 4) {
                Text("Guest")
                    .font(AppTheme.titleFont)

                Text("Browse & listen to previews")
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            // Connect Spotify prompt
            VStack(spacing: 10) {
                Text("Connect Spotify to unlock full features:")
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.secondaryText)

                VStack(alignment: .leading, spacing: 6) {
                    featureBullet("Search songs on Spotify")
                    featureBullet("Link songs to passages")
                    featureBullet("Save to your Spotify library")
                }
            }
            .padding()
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.paddingLarge)
        .padding(.horizontal, AppTheme.paddingMedium)
    }

    private func featureBullet(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(AppTheme.smallCaptionFont)
                .foregroundStyle(AppTheme.sage)
            Text(text)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.primaryText)
        }
    }

    private func profileRow(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(AppTheme.bodyFont)
                .foregroundStyle(color)
                .frame(width: 32)

            Text(title)
                .font(AppTheme.bodyFont)
                .foregroundStyle(AppTheme.primaryText)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall))
    }
}
