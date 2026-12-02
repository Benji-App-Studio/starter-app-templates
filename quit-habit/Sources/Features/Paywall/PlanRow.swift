import SwiftUI

/// One plan: title, the saving for the yearly plan, what it works out to, and the price.
struct PlanRow: View {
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
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(plan.title)
                            .font(Theme.Typeface.labelStrong)
                            .foregroundStyle(Theme.ink)
                        if let savingsPercent {
                            Text("Save \(savingsPercent)%")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.goldInk)
                        }
                    }
                    Text(plan.id == .yearly ? "\(plan.displayPricePerWeek) a week, billed yearly" : "Billed every \(plan.period)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(plan.displayPrice)
                    .font(Theme.Typeface.figure)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .layoutPriority(1)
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
