import SwiftUI

/// This week, from the phone's first weekday, with a mark on days that had reviews.
struct WeekRow: View {
    let streak: Streak
    var revealed = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var days: [Date] {
        let calendar = Calendar.current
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
                        RoundedRectangle(cornerRadius: 7).fill(Theme.raised)
                        // The day's tick is wiped on from the left.
                        RoundedRectangle(cornerRadius: 7)
                            .fill(Theme.flame)
                            .overlay { Image(systemName: "checkmark").font(.system(size: 13, weight: .heavy)).foregroundStyle(.white) }
                            .mask(alignment: .leading) { Rectangle().frame(width: active ? 30 : 0) }
                    }
                    .frame(width: 30, height: 36)
                    .animation(Motion.step.delay(reduceMotion ? 0 : Double(offset) * 0.07), value: revealed)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))), \(streak.isActive(day) ? "studied" : "no study")")
            }
        }
    }
}
