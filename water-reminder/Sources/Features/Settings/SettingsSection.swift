import SwiftUI

/// A group of settings: an optional small title, then each row on its own soft rounded card, a
/// few points apart.
struct SettingsSection<Content: View>: View {
    var title: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if let title {
                Text(title)
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .padding(.leading, Theme.Spacing.xs)
                    .accessibilityAddTraits(.isHeader)
            }
            Group(subviews: content) { rows in
                ForEach(rows) { row in
                    row
                        .padding(.horizontal, Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.settingsRow))
                }
            }
        }
    }
}
