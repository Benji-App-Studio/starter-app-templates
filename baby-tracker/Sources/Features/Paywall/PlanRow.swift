import SwiftUI

/// One plan on the plans screen. Selected: teal border and a filled check.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var column: CGFloat = 28

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3.weight(.light))
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: column)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(plan.title).font(Theme.Typeface.rowLabel)
                        if let savingsPercent {
                            Text("Save \(savingsPercent)%")
                                .font(Theme.Typeface.micro.weight(.semibold))
                                .foregroundStyle(Theme.onApricot)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, 2)
                                .background(Theme.apricot, in: .capsule)
                        }
                    }
                    Text(plan.id == .yearly ? "\(plan.displayPricePerWeek) a week" : "Billed weekly")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: Theme.Spacing.sm)
                Text("\(plan.displayPrice) / \(plan.period)")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .monospacedDigit()
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: 72)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
