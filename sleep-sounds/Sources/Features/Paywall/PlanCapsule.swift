import SwiftUI

/// One plan as a glass capsule: title and trial on the left with the price under it, the badge and
/// the saving on the right. The selected plan takes the accent's edge and a filled check. At the
/// largest text sizes the capsule becomes a rounded panel and the badge moves under the price, so
/// nothing is squeezed into a pill.
struct PlanCapsule: View {
    let plan: Plan
    let badge: String?
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    private var shape: AnyShape {
        isLarge ? AnyShape(.rect(cornerRadius: Theme.Radius.control)) : AnyShape(.capsule)
    }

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
                    let titleLayout = isLarge
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                        : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
                    titleLayout {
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
                        .fixedSize(horizontal: false, vertical: true)
                    if isLarge {
                        PlanTags(badge: badge, savingsPercent: savingsPercent, alignment: .leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if !isLarge {
                    PlanTags(badge: badge, savingsPercent: savingsPercent, alignment: .trailing)
                }
            }
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.primaryButton + Theme.Spacing.xs)
            .glassEffect(.regular.interactive(), in: shape)
            .overlay {
                shape.stroke(
                    isSelected ? Theme.accent : Theme.hairline,
                    lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline
                )
            }
        }
        .buttonStyle(.plain)
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
