import SwiftUI

/// The top of the ledger page: the app's name, today's date and a double rule.
struct LedgerHeading: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline) {
                Text(AppConfig.name)
                    .font(Theme.Typeface.money)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.md)
                Text(Date.now, format: .dateTime.day().month(.wide).year())
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Rule(double: true)
        }
        .accessibilityElement(children: .combine)
    }
}
