import SwiftUI

/// Centralized app color palette.
enum AppTheme {
    static let accentColor = Color("AccentColor")

    static let primaryText = Color.primary
    static let secondaryText = Color.secondary

    static let cardBackground = Color(.systemBackground)
    static let groupedBackground = Color(.systemGroupedBackground)

    static let spotifyGreen = Color(red: 0.114, green: 0.725, blue: 0.329)

    static let oldTestament = Color.orange.opacity(0.8)
    static let newTestament = Color.blue.opacity(0.8)

    // MARK: - Spacing

    static let paddingSmall: CGFloat = 8
    static let paddingMedium: CGFloat = 16
    static let paddingLarge: CGFloat = 24

    static let cornerRadius: CGFloat = 12
    static let cornerRadiusSmall: CGFloat = 8
}
