import SwiftUI

/// The plan's two windows of the day in words, keyed to the dial's colours.
struct PlanWindows: View {
    let plan: FastingProtocol
    let start: Date

    var body: some View {
        let eatingStarts = start.addingTimeInterval(TimeInterval(plan.fastHours) * 3600)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            PlanWindowLine(title: "Fasting", hours: plan.fastHours, from: start, to: eatingStarts, swatch: Theme.accent)
            PlanWindowLine(title: "Eating", hours: plan.eatHours, from: eatingStarts, to: start.addingTimeInterval(24 * 3600), swatch: Theme.track)
        }
    }
}
