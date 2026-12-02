import SwiftUI

/// The plan's name, its saving, and what it works out to per week or per period.
struct PlanRowTitle: View {
    let plan: Plan
    let savingsPercent: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(plan.title)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                if let savingsPercent {
                    Text("Save \(savingsPercent)%")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.goldInk)
                }
            }
            Text(plan.id == .yearly ? "\(plan.displayPricePerWeek) a week, billed yearly" : "Billed every \(plan.period)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }
}
