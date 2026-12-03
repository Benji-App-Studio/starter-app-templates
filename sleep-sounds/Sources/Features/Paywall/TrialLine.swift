import SwiftUI

/// One date in the trial timeline.
struct TrialLine: View {
    let symbol: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(Theme.Typeface.callout)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(Theme.onSkySecondary)
                .frame(width: Theme.Size.symbolColumn)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onSky)
                Text(detail)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.onSkySecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
