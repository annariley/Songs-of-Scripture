import SwiftUI

/// Centralized design system for Songs of Scripture.
/// All colors, typography, spacing, and reusable modifiers live here.
enum AppTheme {

    // MARK: - Brand Colors

    /// Sage green — primary brand color, used for CTAs and key actions
    static let sage = Color(red: 0.608, green: 0.722, blue: 0.620)
    /// Deeper sage for dark mode primary
    static let sageDark = Color(red: 0.498, green: 0.631, blue: 0.510)

    /// Terracotta — warm accent for highlights and active states
    static let terracotta = Color(red: 0.804, green: 0.502, blue: 0.408)

    /// Muted lavender — secondary accent for tags, badges, and secondary actions
    static let lavender = Color(red: 0.702, green: 0.659, blue: 0.812)

    /// Pastel blue — tertiary accent for info, links, and backgrounds
    static let pastelBlue = Color(red: 0.686, green: 0.792, blue: 0.882)

    // MARK: - Semantic Colors

    static let accentColor = Color("AccentColor")
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    static let tertiaryText = Color(.tertiaryLabel)

    static let cardBackground = Color(.secondarySystemBackground)
    static let groupedBackground = Color(.systemGroupedBackground)
    static let elevatedBackground = Color(.tertiarySystemBackground)
    static let screenBackground = Color(.systemBackground)

    static let spotifyGreen = Color(red: 0.114, green: 0.725, blue: 0.329)

    static let oldTestament = terracotta.opacity(0.7)
    static let newTestament = pastelBlue.opacity(0.8)

    static let error = Color(red: 0.85, green: 0.35, blue: 0.35)

    // MARK: - Typography
    // Headers: serif | Everything else: rounded

    static let displayFont: Font = .system(.largeTitle, design: .serif).weight(.bold)
    static let titleFont: Font = .system(.title2, design: .serif).weight(.semibold)
    static let title3Font: Font = .system(.title3, design: .serif).weight(.medium)
    static let headlineFont: Font = .system(.headline, design: .serif).weight(.semibold)
    static let bodyFont: Font = .system(size: 16, design: .rounded)
    static let subheadlineFont: Font = .system(size: 15, design: .rounded)
    static let captionFont: Font = .system(size: 14, design: .rounded)
    static let smallCaptionFont: Font = .system(size: 12, design: .rounded)

    // MARK: - Spacing

    static let paddingXSmall: CGFloat = 4
    static let paddingSmall: CGFloat = 8
    static let paddingMedium: CGFloat = 16
    static let paddingLarge: CGFloat = 24
    static let paddingXLarge: CGFloat = 32

    // MARK: - Radii

    static let cornerRadius: CGFloat = 14
    static let cornerRadiusSmall: CGFloat = 10
    static let cornerRadiusLarge: CGFloat = 20
    static let cornerRadiusPill: CGFloat = 100

    // MARK: - Shadows

    static let shadowLight: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) =
        (Color.black.opacity(0.06), 8, 0, 2)
    static let shadowMedium: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) =
        (Color.black.opacity(0.10), 12, 0, 4)
}

// MARK: - Reusable View Modifiers

extension View {
    /// Standard card styling with shadow
    func cardStyle() -> some View {
        self
            .padding(AppTheme.paddingMedium)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            .shadow(
                color: AppTheme.shadowLight.color,
                radius: AppTheme.shadowLight.radius,
                x: AppTheme.shadowLight.x,
                y: AppTheme.shadowLight.y
            )
    }

    /// Pill-shaped tag
    func tagStyle(color: Color = AppTheme.lavender) -> some View {
        self
            .font(AppTheme.smallCaptionFont)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.18))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    /// Primary filled button style
    func primaryButtonStyle(color: Color = AppTheme.sage) -> some View {
        self
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(color)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }

    /// Soft outlined button style
    func secondaryButtonStyle(color: Color = AppTheme.sage) -> some View {
        self
            .fontWeight(.medium)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(color.opacity(0.12))
            .foregroundStyle(color)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}
