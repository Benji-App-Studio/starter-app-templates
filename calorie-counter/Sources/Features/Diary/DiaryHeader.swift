import SwiftUI

/// The top of a day, printed like a label title: black heading, a quiet line under it, the heavy bar.
struct DiaryHeader: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
            }
            LabelRule(weight: Theme.Rule.heavy)
                .padding(.top, Theme.Spacing.xxs)
        }
    }
}
