import SwiftUI

/// Today, the last days to cancel, the first charge: the trial with no surprise at the end.
struct TrialTimeline: View {
    let days: Int

    private var reminderDay: Int { max(1, days - 2) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            TrialLine(symbol: "lock.open", title: "Today", detail: "Full access, nothing charged")
            TrialLine(symbol: "calendar", title: "Day \(reminderDay)", detail: "Still free. Cancel in Settings before day \(days) to pay nothing")
            TrialLine(symbol: "creditcard", title: "Day \(days)", detail: "First charge, cancel anytime before")
        }
    }
}
