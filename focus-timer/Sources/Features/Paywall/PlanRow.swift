import SwiftUI

/// One plan: a radio, the name and what it costs, and the saving in the break green.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// At accessibility sizes the saving moves under the price so the name and price keep the width.
    private var savingInline: Bool { dynamicTypeSize.isAccessibilitySize }

    private var detail: String {
        let price = "\(plan.displayPrice) a \(plan.period)"
        let billed = plan.trialDays.map { "\($0) days free, then \(price)" } ?? price
        return plan.id == .yearly ? "\(billed), \(plan.displayPricePerWeek) a week" : billed
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                PlanRadio(isSelected: isSelected)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                    if let savingsPercent, savingInline {
                        PlanSaving(percent: savingsPercent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                if let savingsPercent, !savingInline {
                    PlanSaving(percent: savingsPercent)
                        .fixedSize()
                }
            }
            .padding(.vertical, Theme.Spacing.md)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
