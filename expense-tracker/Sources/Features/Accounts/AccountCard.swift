import SwiftUI

/// An account: type disc, name and type, balance; savings and debt accounts with a goal add a tick
/// bar with the start, percentage and goal underneath.
struct AccountCard: View {
    @Environment(AppModel.self) private var model
    let account: Account

    private var colorIndex: Int {
        switch account.type.group {
        case .spending: 5
        case .savings: 3
        case .debt: 0
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                CategoryDisc(symbol: account.type.symbol, colorIndex: colorIndex)
                VStack(alignment: .leading, spacing: 2) {
                    Text(account.name)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text(account.type.title)
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: Theme.Spacing.xs)
                Text(model.money(account.balance))
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(account.balance < 0 ? Theme.over : Theme.ink)
                    .lineLimit(1)
            }
            if let progress = account.progress, let goal = account.goal {
                TickBar(fraction: progress, height: Theme.Size.tickBar, color: Theme.color(colorIndex))
                HStack {
                    Text(model.money(account.type.group == .debt ? -goal : 0))
                    Spacer()
                    Text(progress, format: .percent.precision(.fractionLength(0)))
                    Spacer()
                    Text(model.money(account.type.group == .debt ? 0 : goal))
                }
                .font(Theme.Typeface.footnote.monospacedDigit())
                .foregroundStyle(Theme.secondary)
            }
        }
        .dashedCard()
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edits the account")
    }
}
