import SwiftUI

/// One selectable plan on the paywall, with its trial badge and savings.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    private var detail: String {
        switch plan.id {
        case .monthly: "Billed monthly"
        case .yearly: plan.displayPricePerMonth.map { "\($0) a month, billed yearly" } ?? "Billed yearly"
        case .lifetime: "Pay once, keep forever"
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(plan.title).font(Theme.Typeface.headline)
                        if let days = plan.trialDays {
                            Text("\(days)-DAY FREE TRIAL")
                                .font(Theme.Typeface.micro)
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Theme.accent, in: .capsule)
                        }
                    }
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                    if let savingsPercent {
                        Text("Save \(savingsPercent)%")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.success)
                    }
                }
                Spacer(minLength: Theme.Spacing.sm)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(plan.displayPrice)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .monospacedDigit()
                    Text(plan.periodLabel)
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.muted)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.md)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
