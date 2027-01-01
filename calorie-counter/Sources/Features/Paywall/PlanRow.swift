import SwiftUI

/// One plan: its name, what it costs in full, and the price a month beside it.
struct PlanRow: View {
    let plan: Plan
    let monthly: Plan?
    let isPicked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.title)
                        .font(Theme.Typeface.strong)
                        .foregroundStyle(Theme.ink)
                    Text(line)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.body)
                }
                Spacer(minLength: Theme.Spacing.xs)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(plan.displayPricePerMonth)
                        .font(Theme.Typeface.strong.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                    Text("a month")
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.muted)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, Theme.Spacing.xl + Theme.Spacing.xxs)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: 66)
            .pickable(isPicked)
        }
        .buttonStyle(.press)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isPicked ? [.isButton, .isSelected] : .isButton)
    }

    private var line: String {
        var parts = ["\(plan.displayPrice) a \(plan.period)"]
        if let detail = PaywallConfig.config(plan.id)?.detail { parts.append(detail) }
        if let monthly, plan.saving(against: monthly) > 0, plan.id != .family { parts.append("\(plan.saving(against: monthly))% less") }
        return parts.joined(separator: ", ")
    }
}
