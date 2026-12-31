import SwiftUI

/// One plan in the two-by-two grid: a badge, the length, the price or the trial, and the price per
/// day. A check sits in the top corner. Unselected tiles are outlined; the chosen one is white with
/// a 3 pt accent border.
struct PlanTile: View {
    let plan: Plan
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(alignment: .top) {
                    if let badge = plan.hasTrial ? "Free trial" : plan.badge {
                        Text(badge)
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(plan.hasTrial ? Theme.onAccent : Theme.onCaramel)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(plan.hasTrial ? Theme.accent : Theme.caramel, in: .capsule)
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    CheckMark(isOn: isSelected)
                }
                Spacer(minLength: 0)
                Text(plan.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Text(plan.hasTrial ? "\(plan.trialDays) days free" : plan.displayPrice)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(plan.hasTrial ? "Then \(plan.priceAndPeriod)" : "\(plan.displayPricePerDay)/day")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.leading)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.planTile, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .fill(isSelected ? Theme.surface : .clear)
                    .shadow(color: isSelected ? Theme.shadow : .clear, radius: 8, y: 3)
            }
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.outline, lineWidth: isSelected ? 3 : 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
