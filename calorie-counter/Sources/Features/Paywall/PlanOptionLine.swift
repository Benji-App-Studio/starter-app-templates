import SwiftUI

/// A plan as a label line: check box, title and trial, price and weekly price, savings on the right.
struct PlanOptionLine: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                    .font(Theme.Typeface.headline.weight(.heavy))
                    .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(plan.title)
                            .font(Theme.Typeface.headline.weight(.heavy))
                            .foregroundStyle(Theme.ink)
                        if let days = plan.trialDays {
                            Text("\(days) days free")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    AdaptiveStack(rowAlignment: .firstTextBaseline, stackedSpacing: Theme.Spacing.xxs) {
                        Text("\(plan.displayPrice) a \(plan.period)")
                        if plan.id == .yearly {
                            Text("\(plan.displayPricePerWeek) a week")
                        }
                    }
                    .font(Theme.Typeface.gramsSmall)
                    .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let savingsPercent {
                    Text("Save \(savingsPercent)%")
                        .font(Theme.Typeface.callout.weight(.heavy))
                        .foregroundStyle(Theme.accentInk)
                }
            }
            .padding(.vertical, Theme.Spacing.sm)
            .overlay(alignment: .bottom) {
                LabelRule(color: Theme.hairline)
            }
        }
        .buttonStyle(RowPressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
