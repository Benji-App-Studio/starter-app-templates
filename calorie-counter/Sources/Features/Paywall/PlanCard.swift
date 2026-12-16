import SwiftUI

/// A selectable plan: name and billed total on the left, the monthly figure on the right. The selected
/// card gets the accent border and its badge tab fused to the corner; the others go grey.
struct PlanCard: View {
    let plan: Plan
    let config: PlanConfig?
    let isSelected: Bool
    var isLoading = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.planName)
                    if plan.months > 1 {
                        Text("\(plan.months) mo · \(plan.displayPrice)")
                            .font(Theme.Typeface.body)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                Text(plan.months > 1 ? "\(plan.displayPricePerMonth) / mo" : "\(plan.displayPrice) / mo")
                    .font(Theme.Typeface.planName.weight(.bold))
            }
            .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
            .redacted(reason: isLoading ? .placeholder : [])
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, badge == nil ? Theme.Spacing.md : Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: plan.months > 1 ? 80 : 56)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 3 : 1)
            }
            .overlay(alignment: .topLeading) {
                if let badge {
                    Text(badge)
                        .font(Theme.Typeface.footnote.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(isSelected ? Theme.accent : Theme.muted,
                                    in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.card, bottomTrailingRadius: Theme.Radius.tile))
                }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
        .sensoryFeedback(.selection, trigger: isSelected) { _, selected in selected }
    }

    private var badge: String? { config?.badge }
}
