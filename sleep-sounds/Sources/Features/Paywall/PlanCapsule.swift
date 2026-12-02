import SwiftUI

/// One plan as a glass capsule: title and trial on the left with the price under it, the badge and
/// the saving on the right. The selected plan takes the accent's edge and a filled check.
struct PlanCapsule: View {
    let plan: Plan
    let badge: String?
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    private var priceLine: String {
        plan.id == .yearly
            ? "\(plan.displayPrice) a year, \(plan.displayPricePerWeek) a week"
            : "\(plan.displayPrice) a week"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.opacity)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(plan.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        if let days = plan.trialDays {
                            Text("\(days) days free")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    Text(priceLine)
                        .font(Theme.Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if badge != nil || savingsPercent != nil {
                    VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                        if let badge {
                            Text(badge)
                                .font(Theme.Typeface.caption.weight(.medium))
                                .foregroundStyle(Theme.ink)
                        }
                        if let savingsPercent {
                            Text("Save \(savingsPercent)%")
                                .font(Theme.Typeface.caption)
                                .monospacedDigit()
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                }
            }
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.primaryButton + Theme.Spacing.xs)
            .glassEffect(.regular.interactive(), in: .capsule)
            .overlay {
                Capsule()
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
