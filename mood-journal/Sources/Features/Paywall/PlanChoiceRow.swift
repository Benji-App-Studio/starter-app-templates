import SwiftUI

/// One plan: its name and what it works out to, the price on the right. The chosen one is outlined
/// in ink; there is no radio dot.
struct PlanChoiceRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                Spacer(minLength: Theme.Spacing.xs)
                VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                    Text(plan.displayPrice)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                    Text("per \(plan.period)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(isSelected ? Theme.lifted : Theme.lifted.opacity(Theme.Opacity.idlePlan), in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.ink : Theme.hairline, lineWidth: isSelected ? Theme.Size.selectedStroke : Theme.Size.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var detail: String {
        guard plan.id == .yearly else { return "Billed every week" }
        let perWeek = "\(plan.displayPricePerWeek) a week"
        guard let savingsPercent else { return perWeek }
        return "\(perWeek), save \(savingsPercent)%"
    }
}
