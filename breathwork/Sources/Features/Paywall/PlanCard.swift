import SwiftUI

/// One plan on the paywall. Selected: white card with a coral check; unselected: translucent.
struct PlanCard: View {
    let plan: Plan
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(plan.title)
                    .font(Theme.Typeface.headline)
                Text("\(plan.displayPricePerMonth)/mo")
                    .font(Theme.Typeface.title3.monospacedDigit())
                Text(plan.id == .yearly ? "\(plan.displayPrice) a year" : "billed monthly")
                    .font(Theme.Typeface.caption)
                    .opacity(0.7)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 104)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.top, Theme.Spacing.sm)
            .foregroundStyle(isSelected ? Theme.Dusk.onLight : Theme.Dusk.ink)
            .background(isSelected ? Color.white : Theme.Dusk.card, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.Dusk.coral : Theme.Dusk.cardStroke, lineWidth: isSelected ? 2 : 1)
            }
            .overlay(alignment: .top) {
                if let days = plan.trialDays {
                    Text("\(days)-day free trial")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.breathGradient, in: .capsule)
                        .offset(y: -12)
                }
            }
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.Dusk.coral)
                        .padding(Theme.Spacing.xs)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
