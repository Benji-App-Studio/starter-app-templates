import SwiftUI

/// One plan: a drop that fills when chosen, the plan and its weekly price, the price on the right.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "drop.fill" : "drop")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.symbolColumn)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(plan.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        if let savingsPercent {
                            Text("Save \(savingsPercent)%")
                                .font(Theme.Typeface.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.accentInk)
                        }
                    }
                    Text(plan.id == .yearly ? "\(plan.displayPricePerWeek) a week" : "Billed weekly")
                        .font(Theme.Typeface.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(plan.displayPrice) a \(plan.period)")
                    .font(Theme.Typeface.numeralRow)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.vertical, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
