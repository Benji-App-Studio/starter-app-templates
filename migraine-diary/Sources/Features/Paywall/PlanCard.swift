import SwiftUI

/// One plan: a radio, the title and total price on the left, the price per month large on the
/// right. Selected gets the accent border and wash. At accessibility sizes everything stacks.
struct PlanCard: View {
    let plan: Plan
    let config: PlanConfig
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
            .overlay(alignment: .topTrailing) { badge }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var badge: some View {
        if let text = config.badge {
            Text(text.uppercased())
                .font(Theme.Typeface.badge)
                .foregroundStyle(Theme.onWarm)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xxs / 2)
                .background(Theme.warm, in: .capsule)
                .lineLimit(1)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .offset(x: -Theme.Spacing.md, y: -Theme.Spacing.xs)
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(plan.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text(config.trialDays > 0
                 ? "\(config.trialDays) days free, then \(plan.displayPrice) / \(plan.period)"
                 : "\(plan.displayPrice) / \(plan.period)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var priceBlock: some View {
        VStack(alignment: stacked ? .leading : .trailing, spacing: 0) {
            Text(plan.displayPricePerMonth)
                .font(Theme.Typeface.title3.monospacedDigit())
                .foregroundStyle(Theme.ink)
            Text("per month")
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
        }
    }
}
