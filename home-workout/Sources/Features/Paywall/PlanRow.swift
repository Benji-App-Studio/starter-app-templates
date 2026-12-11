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
                    names
                    Spacer(minLength: Theme.Spacing.sm)
                    price
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack { CheckMark(isOn: isSelected); Spacer() }
                    names
                    price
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

    private var names: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(plan.title).font(Theme.Typeface.headline)
                if let savingsPercent {
                    Text("Save \(savingsPercent)%")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 2)
                        .background(Theme.accent, in: .capsule)
                }
            }
            Text(plan.trialDays.map { "\($0) days free, then \(plan.displayPrice) a \(plan.period)" } ?? "Billed every \(plan.period)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }

    private var price: some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text(plan.displayPricePerWeek)
                .font(Theme.Typeface.headline)
                .monospacedDigit()
            Text("per week")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }
}
