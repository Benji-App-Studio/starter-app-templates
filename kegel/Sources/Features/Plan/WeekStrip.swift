import SwiftUI

/// This week, Monday or Sunday first as the locale prefers. Today is an ember pill; days with a
/// session carry a dot.
struct WeekStrip: View {
    let activeDays: Set<Date>

    private var days: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let start = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(days, id: \.self) { day in
                let isToday = Calendar.current.isDateInToday(day)
                let active = activeDays.contains(day)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(day, format: .dateTime.weekday(.abbreviated))
                        .font(Theme.Typeface.small)
                    Text(day, format: .dateTime.day())
                        .font(Theme.Typeface.headline.monospacedDigit())
                    Circle()
                        .fill(active ? (isToday ? Theme.onAccent : Theme.positive) : .clear)
                        .frame(width: Theme.Spacing.xxs + 2, height: Theme.Spacing.xxs + 2)
                }
                .foregroundStyle(isToday ? Theme.onAccent : Theme.muted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.xs)
                .background(isToday ? Theme.accent : .clear, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide).day()))\(isToday ? ", today" : "")\(active ? ", trained" : "")")
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
