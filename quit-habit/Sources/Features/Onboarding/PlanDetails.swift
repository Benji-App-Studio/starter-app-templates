import SwiftUI

/// What the first month holds beyond the numbers in the preview.
struct PlanDetails: View {
    let profile: QuitProfile

    var body: some View {
        let first = Milestone.all[0]
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            DetailRow(
                symbol: "banknote",
                title: "At \(profile.currency.format(profile.costPerDay)) a day",
                detail: "Counted by the second, from the moment you start."
            )
            DetailRow(
                symbol: "flag",
                title: "First milestone in \(first.title)",
                detail: "Then \(Milestone.all.count - 1) more, up to a year."
            )
            DetailRow(
                symbol: "wind",
                title: "A craving button",
                detail: "One minute of slow breathing, any time you need it."
            )
        }
    }
}
