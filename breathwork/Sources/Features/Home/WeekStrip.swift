import SwiftUI

/// This week's seven days: filled where you practised, a ring on today.
struct WeekStrip: View {
    let stats: Stats

    var body: some View {
        let calendar = Calendar.current
        HStack(spacing: 0) {
            ForEach(stats.weekDays(), id: \.self) { day in
                let done = stats.practiced(on: day)
                let today = calendar.isDateInToday(day)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.secondary)
                    ZStack {
                        Circle()
                            .fill(done ? AnyShapeStyle(Theme.breathGradient) : AnyShapeStyle(Theme.hairline))
                        if today {
                            Circle().strokeBorder(Theme.accent, lineWidth: 2).padding(-4)
                        }
                        if done {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(width: 28, height: 28)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))), \(done ? "practised" : "not yet")\(today ? ", today" : "")")
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .card(padding: Theme.Spacing.xs)
    }
}
