import SwiftUI

/// The last seven days as dots: filled on days you stretched.
struct WeekStrip: View {
    let sessions: [ClassSession]

    private var days: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (0..<7).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
    }

    private var active: Set<Date> {
        Set(sessions.map { Calendar.current.startOfDay(for: $0.startedAt) })
    }

    var body: some View {
        HStack {
            ForEach(days, id: \.self) { day in
                let done = active.contains(day)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                    ZStack {
                        Circle().fill(done ? Theme.accent : Theme.well)
                        if done {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Theme.onAccent)
                        }
                    }
                    .frame(width: 32, height: 32)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide)))\(done ? ", stretched" : "")")
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .card(padding: Theme.Spacing.sm)
    }
}
