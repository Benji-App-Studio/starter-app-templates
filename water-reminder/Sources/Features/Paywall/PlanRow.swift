import SwiftUI

/// One plan: a drop that fills when chosen, the plan and its weekly price, the price on the right.
/// At accessibility text sizes the price moves under the plan instead of squeezing it.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var stacked: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "drop.fill" : "drop")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.symbolColumn)
                    .accessibilityHidden(true)
                let layout = stacked
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                    : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
                layout {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        let titleLayout = stacked
                            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs))
                        titleLayout {
                            Text(plan.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            if let savingsPercent {
                                Text("Save \(savingsPercent)%")
                                    .font(Theme.Typeface.subheadline.weight(.semibold))
                                    .foregroundStyle(Theme.accentInk)
                            }
                        }
                        Text(plan.id == .yearly ? "\(plan.displayPricePerWeek) a week" : "Billed weekly")
                            .font(Theme.Typeface.subheadline)
                            .monospacedDigit()
                            .foregroundStyle(Theme.secondary)
                    }
                    if !stacked {
                        Spacer(minLength: Theme.Spacing.xs)
                    }
                    Text("\(plan.displayPrice) a \(plan.period)")
                        .font(Theme.Typeface.numeralRow)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.figure)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
