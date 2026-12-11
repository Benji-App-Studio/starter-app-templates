import SwiftUI

/// One plan on the paywall: a radio, the title and total price on the left, the price per day large
/// on the right. Selected gets the ember border and wash. At accessibility sizes everything stacks.
struct PlanCard: View {
    let plan: Plan
    let badge: String?
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    private var stacked: Bool { typeSize.isAccessibilitySize }

    private var row: AnyLayout {
        stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
    }

    var body: some View {
        Button(action: action) {
            HStack(alignment: stacked ? .top : .center, spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.faint)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                row {
                    titleBlock
                    if !stacked { Spacer(minLength: Theme.Spacing.xs) }
                    priceBlock
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.md)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            (stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                     : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))) {
                Text(plan.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                if let badge {
                    Text(badge)
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onGold)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs / 2)
                        .background(Theme.gold, in: .capsule)
                        .lineLimit(1)
                        .dynamicTypeSize(...Theme.denseTypeLimit)
                }
            }
            Text("\(plan.displayPrice) / \(plan.period)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
    }

    private var priceBlock: some View {
        VStack(alignment: stacked ? .leading : .trailing, spacing: 0) {
            Text(plan.displayPricePerDay)
                .font(Theme.Typeface.stat.monospacedDigit())
                .foregroundStyle(Theme.ink)
            Text("per day")
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
        }
    }
}
