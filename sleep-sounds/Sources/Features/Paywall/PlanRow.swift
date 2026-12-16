import SwiftUI

/// One plan as a radio card: the circle, the name and what it covers on the left, the price per
/// month and how it bills on the right. The chosen plan takes a lavender wash and edge.
struct PlanRow: View {
    let plan: Plan
    let badge: String?
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            HStack(alignment: dynamicTypeSize.isAccessibilitySize ? .top : .center, spacing: Theme.Spacing.sm) {
                radio
                if dynamicTypeSize.isAccessibilitySize {
                    // One column at the largest sizes, so no word is split across lines.
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        titleText
                        badgeText
                        billingText
                        Text("\(plan.displayPricePerMonth)/mo")
                            .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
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
                    VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                        Text("\(plan.displayPricePerMonth)/mo")
                            .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                            .foregroundStyle(Theme.onSky)
                        Text("billed \(cadence)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.onSkySecondary)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md)
            .background(isSelected ? Theme.accent.opacity(0.22) : Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.answer))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.answer)
                    .strokeBorder(isSelected ? Theme.accent : Theme.skyStroke, lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// A ring; chosen, it fills with lavender around a white centre.
    private var radio: some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? Theme.accent : Theme.onSky.opacity(0.3), lineWidth: Theme.Stroke.selected)
            if isSelected {
                Circle()
                    .fill(Theme.accent)
                    .padding(4)
                Circle()
                    .fill(Theme.onSky)
                    .frame(width: 8, height: 8)
            }
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }

    private var titleText: some View {
        Text(plan.title)
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.onSky)
    }

    @ViewBuilder private var badgeText: some View {
        if let badge {
            Text(badge)
                .font(Theme.Typeface.caption2.weight(.bold))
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

    private var cadence: String {
        switch plan.period {
        case "year": "yearly"
        case "month": "monthly"
        case "week": "weekly"
        default: "every \(plan.period)"
        }
    }

    private var billing: String {
        if let days = plan.trialDays {
            return "\(days) days free, then \(plan.displayPrice)/\(plan.period)"
        }
        return "\(plan.displayPrice) per \(plan.period)"
    }
}
