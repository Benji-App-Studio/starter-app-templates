import SwiftUI

/// Above the ring: the streak and the last seven nights as moons across the width, today on the
/// right in a dawn ring. A night's moon is lit by the share of its goal and is full and gold only
/// when the goal was reached, so an empty week still shows its seven dark nights. The height never
/// changes, so the ring below never resizes.
struct WeekMoons: View {
    let fasts: [Fast]
    let active: Fast?

    var body: some View {
        TimelineView(.everyMinute) { timeline in
            let streak = Streaks(fasts: fasts, now: timeline.date).current
            let days = DayHours.week(fasts: fasts, active: active, now: timeline.date)
            VStack(spacing: Theme.Spacing.xs) {
                WeekMoonsTitle(streak: streak, reachedNights: days.count(where: \.reached))
                // Spread edge to edge, so the first moon lines up with the title and today with
                // the right margin.
                HStack(spacing: 0) {
                    ForEach(days) { day in
                        if !day.isFirst(in: days) {
                            Spacer(minLength: Theme.Spacing.xxs)
                        }
                        Moon(kind: day.moon, isToday: day.isToday)
                            .frame(width: Theme.Size.weekMoon, height: Theme.Size.weekMoon)
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(streak > 0 ? "\(streak)-day streak" : "This week")
            .accessibilityValue(days.map(\.spoken).joined(separator: ", "))
        }
    }
}
