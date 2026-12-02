import SwiftUI

/// The top of the ledger page: the app's name, today's date and a double rule. The date goes under
/// the name when both no longer fit on one line.
struct LedgerHeading: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    name
                    Spacer(minLength: Theme.Spacing.md)
                    date
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    name
                    date
                }
            }
            Rule(double: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text(AppConfig.name)
            .font(Theme.Typeface.money)
            .foregroundStyle(Theme.ink)
    }

    private var date: some View {
        Text(Date.now, format: .dateTime.day().month(.wide).year())
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
    }
}
