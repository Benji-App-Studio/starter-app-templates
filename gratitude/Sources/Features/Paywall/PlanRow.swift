import SwiftUI

/// One plan. Selected: accent outline, soft wash and a filled tick; otherwise a plain card.
struct PlanRow: View {
    let plan: Plan
    let isSelected: Bool
    let select: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: select) {
            HStack(spacing: Theme.Spacing.sm) {
                if typeSize.isAccessibilitySize {
                    // Whole words at the largest sizes: one column, the monthly price as a line of its own.
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        title
                        trialBadge
                        Text("\(plan.displayPrice) per \(plan.period)")
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                        Text("\(plan.displayPricePerMonth) a month")
                            .font(Theme.Typeface.subheadline.monospacedDigit())
                            .foregroundStyle(Theme.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack(spacing: Theme.Spacing.xs) {
                            title
                            trialBadge
                        }
                        Text("\(plan.displayPrice) per \(plan.period)")
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(plan.displayPricePerMonth)
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .foregroundStyle(Theme.ink)
                        Text("a month")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                SelectionMark(isSelected: isSelected)
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .padding(Theme.Spacing.md)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .redacted(reason: plan.price == 0 ? .placeholder : [])
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var title: some View {
        Text(plan.title)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
    }

    @ViewBuilder
    private var trialBadge: some View {
        if let days = plan.trialDays {
            Text("\(days)-day free trial")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onAccent)
                .lineLimit(1)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.accent, in: .capsule)
        }
    }
}
