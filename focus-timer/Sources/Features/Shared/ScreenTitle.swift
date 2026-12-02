import SwiftUI

/// A screen's name set in Unbounded at display size, the same face as the timer's digits, with an
/// optional quiet line under it. Stands in for the system navigation title, which is hidden.
struct ScreenTitle: View {
    let title: String
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.screenTitle)
                .tracking(Theme.Typeface.titleTracking)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.titleFit)
                .accessibilityAddTraits(.isHeader)
            if let detail {
                Text(detail)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Theme.Spacing.xs)
    }
}
