import SwiftUI

/// A section title on the ruled settings page: sentence case, quiet, close to its rows.
struct SettingsSectionTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .padding(.top, Theme.Spacing.lg)
            .accessibilityAddTraits(.isHeader)
    }
}
