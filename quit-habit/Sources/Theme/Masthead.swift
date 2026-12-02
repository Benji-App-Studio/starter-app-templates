import SwiftUI

/// A screen title in the app's own face: Manrope Bold at display size, tightened a little as large
/// type wants, with an optional quiet line under it. Used in place of the system navigation title.
struct Masthead: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.masthead)
                .tracking(Theme.Tracking.masthead)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .minimumScaleFactor(Theme.Scale.title)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
