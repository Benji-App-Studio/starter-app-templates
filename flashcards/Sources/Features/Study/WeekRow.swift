import SwiftUI

/// This week, Monday to Sunday, with a mark on days that had reviews.
struct WeekRow: View {
    let streak: Streak
    var revealed = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var days: [Date] {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        let start = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(Array(days.enumerated()), id: \.element) { offset, day in
                let active = streak.isActive(day) && revealed
                let isToday = Calendar.current.isDateInToday(day)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.caption.weight(isToday ? .bold : .regular))
                        .foregroundStyle(isToday ? Theme.ink : Theme.secondary)
                    ZStack {
                        Circle()
                            .fill(active ? Theme.peach : Theme.raised)
                        if active {
                            Image(systemName: "checkmark").font(.caption.weight(.heavy)).foregroundStyle(.white)
                        }
                    }
                    .frame(width: 32, height: 32)
                    .animation(Motion.quick.delay(reduceMotion ? 0 : 0.3 + Double(offset) * 0.06), value: revealed)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))), \(streak.isActive(day) ? "studied" : "no study")")
            }
        }
    }
}
