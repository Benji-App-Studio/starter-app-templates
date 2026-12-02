import SwiftUI

/// The running total under the answers: the daily number the answers so far add up to. It is
/// rewritten (counting) each time an option is picked.
struct DailyNumberLine: View {
    let cents: Int
    let currency: String

    var body: some View {
        VStack(spacing: 0) {
            LeaderRow(label: "Your daily number", labelStyle: Theme.ink) {
                MoneyText(cents: cents, currency: currency, font: Theme.Typeface.money, color: Theme.accent)
            }
            .padding(.vertical, Theme.Spacing.sm)
            Rule(double: true)
        }
    }
}
