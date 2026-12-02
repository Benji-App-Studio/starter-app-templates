import SwiftUI

/// The masthead of each tab, set like the head of a ledger page: the serif title, one quiet line on
/// the same baseline at the right, and a double rule under both. The line moves under the title when
/// the two no longer fit side by side.
struct ScreenHeader: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .lastTextBaseline, spacing: Theme.Spacing.md) {
                    titleText
                    Spacer(minLength: 0)
                    subtitleText
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    titleText
                    subtitleText
                }
            }
            Rule(double: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var titleText: some View {
        Text(title)
            .font(Theme.Typeface.display)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var subtitleText: some View {
        if let subtitle {
            Text(subtitle)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .lineLimit(1)
        }
    }
}
