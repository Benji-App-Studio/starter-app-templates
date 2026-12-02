import SwiftUI

/// A section of the ruled settings page: a serif title close to its rows, a rule, then the rows,
/// each of which brings its own rule underneath.
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(Theme.Typeface.money)
                .foregroundStyle(Theme.ink)
                .padding(.bottom, Theme.Spacing.xs)
                .accessibilityAddTraits(.isHeader)
            Rule()
            content
        }
    }
}
