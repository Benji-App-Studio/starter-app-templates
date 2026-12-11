import SwiftUI

/// One plan: title, an optional badge and the price line, which mentions the trial when it applies.
struct PlanCard: View {
    let plan: Plan
    let badge: String?
    let usesTrial: Bool
    let isSelected: Bool
    let action: () -> Void

    private var priceLine: String {
        if usesTrial, let days = plan.trialDays {
            return "Free for \(days) days, then \(plan.displayPrice)/\(plan.period)"
        }
        return plan.id == .yearly ? "\(plan.displayPricePerWeek) a week, billed yearly" : "Billed weekly"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.headline)
                    Text(priceLine)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(plan.displayPrice)/\(plan.period)")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
            }
            .overlay(alignment: .topTrailing) {
                if let badge {
                    Text(badge)
                        .font(Theme.Typeface.small.weight(.bold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 3)
                        .background(Theme.accent, in: .capsule)
                        .offset(x: -Theme.Spacing.md, y: -10)
                }
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
