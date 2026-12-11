import SwiftUI

/// One plan on the offer page: a check, the name and billing line, a badge, and the price.
struct PlanRow: View {
    let plan: Plan
    let isSelected: Bool
    var savings: String?
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// At accessibility sizes the price drops under the name instead of squeezing it letter by letter.
    private var rowLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    private var titleLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
    }

    var body: some View {
        Button(action: action) {
            rowLayout {
                CheckMark(isOn: isSelected)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    titleLayout {
                        Text(plan.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        if let badge = plan.badge {
                            Text(badge)
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(plan.hasTrial ? Theme.onAccent : Theme.onGold)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, 2)
                                .background(plan.hasTrial ? Theme.accent : Theme.gold, in: .capsule)
                        }
                    }
                    Text(plan.billingLine)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if let savings {
                        Text(savings)
                            .font(Theme.Typeface.small.weight(.semibold))
                            .foregroundStyle(Theme.success)
                    }
                }
                if !typeSize.isAccessibilitySize {
                    Spacer(minLength: Theme.Spacing.xs)
                }
                VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 0) {
                    Text(plan.displayPricePerDay)
                        .font(Theme.Typeface.headline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                    Text("per day")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.planCard, alignment: .leading)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .motion(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("plan-\(plan.id.rawValue)")
    }
}
