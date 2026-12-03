import SwiftUI

/// A group of settings rows: an expanded light title, then the rows on the page between
/// hairlines. No cards; the rows are the surface.
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                // The expanded face is wide: a size down keeps "Development" on one line.
                .dynamicTypeSize(...DynamicTypeSize.accessibility4)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 0) {
                Divider().overlay(Theme.hairline)
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        row
                        Divider().overlay(Theme.hairline)
                    }
                }
            }
        }
    }
}
