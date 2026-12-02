import SwiftUI

/// One plan: title, the saving for the yearly plan, what it works out to, and the price. At
/// accessibility text sizes the price moves under the title instead of squeezing it.
struct PlanRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.unselected)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        PlanRowTitle(plan: plan, savingsPercent: savingsPercent)
                        PlanRowPrice(price: plan.displayPrice)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    PlanRowTitle(plan: plan, savingsPercent: savingsPercent)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    PlanRowPrice(price: plan.displayPrice)
                        .layoutPriority(1)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionRow + Theme.Spacing.xs)
            .background(isSelected ? Theme.accentWash : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
