import SwiftUI

/// One plan in the carousel. The yearly card carries the Popular tag, its trial, the struck-through
/// cost of a year of weekly, and the per-week price.
struct PlanCard: View {
    let plan: Plan
    let weekly: Plan?
    let isSelected: Bool
    let select: () -> Void

    private var strikePrice: String? {
        guard plan.id == .yearly, let weekly, weekly.price > 0 else { return nil }
        return (weekly.price * 52).formatted(.currency(code: weekly.currencyCode).precision(.fractionLength(2)))
    }

    var body: some View {
        Button(action: select) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    if plan.id == .yearly {
                        Text("Popular")
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.onAccent)
                            .padding(.horizontal, Theme.Spacing.xs - 2)
                            .padding(.vertical, 2)
                            .background(Theme.gold, in: .capsule)
                            .fixedSize()
                    }
                }
                if let days = plan.trialDays {
                    Text("\(days)-day free trial")
                        .font(Theme.Typeface.captionStrong)
                        .foregroundStyle(Theme.accent)
                }
                Spacer(minLength: 0)
                if let strikePrice {
                    Text(strikePrice)
                        .font(Theme.Typeface.caption)
                        .strikethrough()
                        .foregroundStyle(Theme.muted)
                }
                Text(plan.displayPrice)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(plan.id == .weekly ? "per week" : "\(plan.displayPricePerWeek) / week")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.planCardHeight, alignment: .leading)
            .background(isSelected ? Theme.accentTint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? Theme.Line.selection : Theme.Line.hairline))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
