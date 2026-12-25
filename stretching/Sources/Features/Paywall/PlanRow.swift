import SwiftUI

/// One plan on the paywall: name, savings, the weekly price, and the billed price.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    CheckMark(isOn: isSelected)
                    names(stacked: false)
                    Spacer(minLength: Theme.Spacing.sm)
                    price(alignment: .trailing)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack { CheckMark(isOn: isSelected); Spacer() }
                    names(stacked: true)
                    price(alignment: .leading)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? Theme.Stroke.selected : 1)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Side by side when the row fits; at large sizes the savings badge drops below the name.
    private func names(stacked: Bool) -> some View {
        let title = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        return VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            title {
                Text(plan.title).font(Theme.Typeface.headline)
                if let savingsPercent {
                    Text("Save \(savingsPercent)%")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onAccent)
                        .lineLimit(1)
                        .fixedSize()
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 2)
                        .background(Theme.accent, in: .capsule)
                }
            }
            Text(plan.trialDays.map { "\($0) days free, then \(plan.displayPrice) a \(plan.period)" } ?? "\(plan.displayPrice) a \(plan.period)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }

    private func price(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(plan.displayPricePerWeek)
                .font(Theme.Typeface.headline)
                .monospacedDigit()
            Text("per week")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }
}
