import SwiftUI

/// Title over the billed price (with the saving in mint), the monthly price on the right.
/// The selected plan gets an accent border and a check badge on its top-right corner.
struct PlanCard: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    if plan.id == .yearly {
                        HStack(spacing: Theme.Spacing.xs) {
                            Text(plan.displayPrice)
                                .foregroundStyle(Theme.secondary)
                                .monospacedDigit()
                            if let savingsPercent {
                                Text("Save \(savingsPercent)%")
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Theme.mint)
                            }
                        }
                        .font(Theme.Typeface.caption)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(plan.displayPricePerMonth)/month")
                    .font(isSelected ? Theme.Typeface.headline : Theme.Typeface.callout)
                    .foregroundStyle(isSelected ? Theme.ink : Theme.secondary)
                    .monospacedDigit()
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? Theme.accentSoft.opacity(0.5) : Theme.surface,
                        in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
            }
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.heavy))
                        .dynamicTypeSize(...Theme.TypeCap.glyph)
                        .foregroundStyle(Theme.onAccent)
                        .frame(width: Theme.Size.planBadge, height: Theme.Size.planBadge)
                        .background(Theme.accent, in: .circle)
                        .overlay { Circle().strokeBorder(Theme.background, lineWidth: 2) }
                        .offset(x: Theme.Spacing.xs, y: -Theme.Spacing.xs)
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
