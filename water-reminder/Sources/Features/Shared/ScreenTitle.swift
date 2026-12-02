import SwiftUI

/// A screen's title in SF Rounded, with an optional quiet line under it. Drawn in the content so
/// every title is rounded (the system's large titles are not).
struct ScreenTitle: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
            }
        }
    }
}
