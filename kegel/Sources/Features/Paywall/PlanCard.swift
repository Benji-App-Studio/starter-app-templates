import SwiftUI

/// One plan on the paywall: a radio, the title and total price on the left, the price per day large
/// on the right. Selected gets the ember border and wash.
struct PlanCard: View {
    let plan: Plan
    let badge: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.faint)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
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
                        }
                    }
                    Text("\(plan.displayPrice) / \(plan.period)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                Spacer(minLength: Theme.Spacing.xs)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(plan.displayPricePerDay)
                        .font(Theme.Typeface.stat.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                    Text("per day")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.muted)
                }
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
}
