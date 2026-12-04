import SwiftUI

/// One plan: a badge on top, the title and total, the per-week price and the computed saving.
struct PlanCard: View {
    let plan: Plan
    let savings: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                if let badge = plan.badge {
                    Text(badge)
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(isSelected ? Theme.onAccent : Theme.onApricot)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.xxs + 2)
                        .background(isSelected ? Theme.accent : Theme.apricot)
                }
                HStack(spacing: Theme.Spacing.sm) {
                    CheckMark(isOn: isSelected)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(plan.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        Text(plan.displayPrice).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                        Text("\(plan.displayPricePerWeek) / week")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        if let savings {
                            Text("\(savings)% off")
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.success)
                        }
                    }
                }
                .padding(Theme.Spacing.md)
            }
            .background(isSelected ? Theme.accentSoft : Theme.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.row))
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
