import SwiftUI

/// The last seven days, each a dot that fills when the workout was finished that day.
struct WeekStrip: View {
    let doneDays: Set<Date>

    private var days: [Date] {
        let today = Calendar.current.startOfDay(for: .now)
        return (0..<7).reversed().compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: today) }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let isDone = doneDays.contains(day)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.muted)
                    ZStack {
                        Circle()
                            .fill(isDone ? Theme.gold : Theme.track)
                        if isDone {
                            Image(systemName: "flame.fill")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Theme.onGold)
                        }
                    }
                    .frame(width: 32, height: 32)
                    .overlay {
                        if Calendar.current.isDateInToday(day) {
                            Circle().strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))), \(isDone ? "workout done" : "no workout")")
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
