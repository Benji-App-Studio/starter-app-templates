import SwiftUI

/// Today, the reminder, the first charge: the trial with no surprise at the end.
struct TrialTimeline: View {
    let days: Int

    private var reminderDay: Int { max(1, days - 2) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            TrialLine(symbol: "lock.open", title: "Today", detail: "Full access, nothing charged")
            TrialLine(symbol: "bell", title: "Day \(reminderDay)", detail: "A reminder before the trial ends")
            TrialLine(symbol: "creditcard", title: "Day \(days)", detail: "First charge, cancel anytime before")
        }
    }
}
