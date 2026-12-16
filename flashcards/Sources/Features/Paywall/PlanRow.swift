import SwiftUI

/// One plan on the paywall: a radio, the name and terms, the price. The chosen one sits on a soft fill.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    private var detail: String {
        switch plan.id {
        case .monthly: "Billed monthly"
        case .yearly:
            if plan.trialDays != nil { "then \(plan.displayPrice) per year" }
            else { plan.displayPricePerMonth.map { "\($0) a month, billed yearly" } ?? "Billed yearly" }
        case .lifetime: "Pay once, keep forever"
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(plan.title).font(Theme.Typeface.body.weight(.semibold))
                        if let days = plan.trialDays {
                            Text("\(days)-DAY FREE TRIAL")
                                .font(Theme.Typeface.micro)
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Theme.accent, in: .capsule)
                        } else if let savingsPercent {
                            Text("SAVE \(savingsPercent)%")
                                .font(Theme.Typeface.micro)
                                .foregroundStyle(Theme.success)
                        }
                    }
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: Theme.Spacing.sm)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(plan.displayPrice)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(isSelected ? Theme.ink : Theme.secondary)
                        .monospacedDigit()
                    Text(plan.periodLabel)
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.muted)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(isSelected ? Theme.field : .clear, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(Theme.accent.opacity(isSelected ? 0.5 : 0), lineWidth: 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
