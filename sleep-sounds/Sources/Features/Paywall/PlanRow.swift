import SwiftUI

/// One plan as a radio card: the circle, the name and its tag, the billing line, the monthly price.
struct PlanRow: View {
    let plan: Plan
    let badge: String?
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            HStack(alignment: dynamicTypeSize.isAccessibilitySize ? .top : .center, spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(isSelected ? Theme.moon : Theme.skyStroke)
                    .accessibilityHidden(true)
                if dynamicTypeSize.isAccessibilitySize {
                    // One column at the largest sizes, so no word is split across lines.
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        titleText
                        badgeText
                        billingText
                        Text("\(plan.displayPricePerMonth) per month")
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .foregroundStyle(Theme.onSky)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack(spacing: Theme.Spacing.xs) {
                            titleText
                            badgeText
                        }
                        billingText
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(plan.displayPricePerMonth)
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .foregroundStyle(Theme.onSky)
                        Text("per month")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.onSkySecondary)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.primaryButton + Theme.Spacing.md)
            .background(isSelected ? Theme.onSky.opacity(0.14) : Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.moon : Theme.skyStroke, lineWidth: isSelected ? 2 : Theme.Stroke.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var titleText: some View {
        Text(plan.title)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.onSky)
    }

    @ViewBuilder private var badgeText: some View {
        if let badge {
            Text(badge)
                .font(Theme.Typeface.caption.weight(.bold))
                .foregroundStyle(Theme.skyTop)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, 2)
                .background(Theme.moon, in: .capsule)
        }
    }

    private var billingText: some View {
        Text(billing)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.onSkySecondary)
    }

    private var billing: String {
        if let days = plan.trialDays {
            return "\(days) days free, then \(plan.displayPrice) per \(plan.period)"
        }
        return "\(plan.displayPrice) billed every \(plan.period)"
    }
}
