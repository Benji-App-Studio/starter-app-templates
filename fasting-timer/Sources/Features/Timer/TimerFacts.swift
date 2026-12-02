import SwiftUI

/// Two facts under the ring: when the fast started and when it reaches its goal, or, before a
/// fast, the usual start and when a fast started now would end.
struct TimerFacts: View {
    @Environment(FastingPreferences.self) private var preferences
    let active: Fast?
    let plan: FastingProtocol
    let now: Date

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            if let active {
                Fact(label: "Started", date: active.startedAt, now: now)
                Fact(label: "Goal", date: active.goalDate, now: now, highlighted: active.isGoalReached(at: now))
            } else {
                Fact(
                    label: "Usual start",
                    date: FastCalendar.nextOccurrence(hour: preferences.startHour, minute: preferences.startMinute, after: now),
                    now: now
                )
                Fact(label: "If you start now", date: now.addingTimeInterval(TimeInterval(plan.fastHours) * 3600), now: now)
            }
        }
    }
}
