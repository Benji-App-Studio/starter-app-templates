import SwiftUI

/// "Yearly ........ $39.99 a year", with the weekly price and saving on the line under it.
/// The chosen plan is ticked in the leading column.
struct PlanStatementLine: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.leadingColumn)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    LeaderRow(label: plan.title, labelStyle: Theme.ink) {
                        Text("\(plan.displayPrice) a \(plan.period)")
                            .font(Theme.Typeface.money)
                            .foregroundStyle(Theme.ink)
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(detail)
                            .foregroundStyle(Theme.secondary)
                        if let savingsPercent {
                            Text("Save \(savingsPercent)%")
                                .foregroundStyle(Theme.accent)
                                .bold()
                        }
                    }
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                }
            }
            .padding(.vertical, Theme.Spacing.md)
            .contentShape(.rect)
        }
        .buttonStyle(RowPressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var detail: String {
        if let days = plan.trialDays {
            return "\(days)-day free trial, then \(plan.displayPricePerWeek) a week"
        }
        return plan.id == .weekly ? "Billed weekly" : "\(plan.displayPricePerWeek) a week"
    }
}
