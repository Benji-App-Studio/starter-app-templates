import SwiftUI

/// A line of "Your Dayline plan".
struct PlanSummaryRow: View {
    let symbol: String
    let color: TaskColor
    let title: String
    let time: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            TaskIcon(symbol: symbol, color: color.color)
            VStack(alignment: .leading, spacing: 2) {
                Text(time).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}
