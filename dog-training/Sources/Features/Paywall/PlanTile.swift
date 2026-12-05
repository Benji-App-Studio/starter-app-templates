import SwiftUI

/// One plan in the two-by-two grid: a badge, the length, the price or the trial, and the price per
/// day. A check sits in the top corner.
struct PlanTile: View {
    let plan: Plan
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(alignment: .top) {
                    if let badge = plan.badge {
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
                Text(plan.hasTrial ? "Then \(plan.displayPrice) / week" : "\(plan.displayPricePerDay)/day")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.leading)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.planTile, alignment: .leading)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
