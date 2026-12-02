import SwiftUI

/// One plan: its name and saving at the top, the price, and what it comes to per week.
struct PlanKey: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(plan.title)
                        .font(Theme.Typeface.label)
                    Spacer(minLength: 0)
                    if let savingsPercent {
                        Text("Save \(savingsPercent)%")
                            .font(Theme.Typeface.captionStrong)
                            .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(isSelected ? Theme.onAccent : Theme.streakSoft, in: .capsule)
                            .lineLimit(1)
                            .fixedSize()
                    }
                }
                Spacer(minLength: Theme.Spacing.sm)
                Text(plan.displayPrice)
                    .font(Theme.Typeface.numeralSmall)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(isSelected ? Theme.onAccentSecondary : Theme.secondary)
                    .lineLimit(2, reservesSpace: true)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.planKey, alignment: .topLeading)
        }
        .buttonStyle(KeyButtonStyle(isSelected: isSelected))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var detail: String {
        switch plan.id {
        case .weekly: "per week, billed weekly"
        case .yearly: "per year, \(plan.displayPricePerWeek) a week"
        }
    }
}
