import SwiftUI

/// The one number people open the app for, the tally under it, and what it means for each day.
struct LeftToSpend: View {
    @Environment(AppModel.self) private var model
    let board: Board
    let isCurrent: Bool

    private var isOver: Bool { board.left < -0.004 }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            VStack(alignment: .leading, spacing: -4) {
                Text(caption)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                RollingMoney(value: abs(board.left))
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(isOver ? Theme.over : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            TickBar(fraction: isOver ? 1 : 1 - board.usedPart, isOver: isOver)
                .accessibilityHidden(true)
            Text(detail)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityElement(children: .combine)
    }

    private var caption: String {
        if isOver { return isCurrent ? "Spent too much" : "Spent too much in this period" }
        return isCurrent ? "Left to spend" : "Left at the end"
    }

    private var detail: String {
        var parts = ["of \(model.money(board.total + board.carried))"]
        if abs(board.carried) > 0.004 {
            parts[0] += ", \(model.money(abs(board.carried))) \(board.carried > 0 ? "kept" : "owed") from \(model.frequency.lastOne)"
        }
        let days = board.period.daysLeft(from: model.today)
        if isCurrent, !isOver, days > 1 {
            parts.append("\(model.money(board.left / Double(days))) a day until \(board.period.lastDay.formatted(.dateTime.month(.abbreviated).day()))")
        }
        return parts.joined(separator: " · ")
    }
}
