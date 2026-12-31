import SwiftUI

/// One plan on the paywall. The price you pay is the big one, and the price of a week is under it.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ViewThatFits(in: .horizontal) {
                row
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack { CheckMark(isOn: isSelected); Spacer() }
                    names(stacked: true)
                    price(alignment: .leading)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(.vertical, Theme.Spacing.md)
            .padding(.horizontal, Theme.Spacing.sm)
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

    private var row: some View {
        HStack(spacing: 0) {
            CheckMark(isOn: isSelected)
                .padding(.trailing, Theme.Spacing.sm)
            names(stacked: false)
            Spacer(minLength: Theme.Spacing.xs)
            price(alignment: .trailing)
        }
    }

    /// Side by side when the row fits; at large sizes the savings badge drops below the name.
    private func names(stacked: Bool) -> some View {
        let title = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        return VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            title {
                Text(plan.title)
                    .font(Theme.Typeface.headline)
                    .fixedSize()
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
            Text(plan.trialDays.map { "\($0) days free first" } ?? "Billed every \(plan.period)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }

    private func price(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text("\(plan.displayPrice) a \(plan.period)")
                .font(Theme.Typeface.headline)
                .monospacedDigit()
            Text("\(plan.displayPricePerWeek) a week")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }
}
