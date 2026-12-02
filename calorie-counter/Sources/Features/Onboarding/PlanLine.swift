import SwiftUI

/// A line of the plan label: name on the left, an optional share column, the value on the right.
struct PlanLine: View {
    let name: String
    let value: String
    var share: String?
    var key: Color?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            if let key { ColorKey(color: key) }
            Text(name)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let share {
                Text(share)
                    .font(Theme.Typeface.gramsSmall)
                    .foregroundStyle(Theme.secondary)
            }
            Text(value)
                .font(Theme.Typeface.grams)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .frame(minWidth: Theme.Size.valueColumn, alignment: .trailing)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}
