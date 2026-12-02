import SwiftUI

/// The top of a day, printed like a label title: a compressed black masthead, a quiet line under
/// it, the heavy bar.
struct DiaryHeader: View {
    let title: String
    var subtitle: String?

    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = Theme.Typeface.mastheadSize

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.masthead(size: titleSize))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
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
