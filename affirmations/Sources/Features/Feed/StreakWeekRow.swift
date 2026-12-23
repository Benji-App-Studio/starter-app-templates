import SwiftUI

/// Monday to Sunday as seven dots: a marigold check for a day practiced, a ring around today.
struct StreakWeekRow: View {
    let week: [StreakDay]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(week) { day in
                VStack(spacing: Theme.Spacing.xs) {
                    Text(day.label)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(day.isToday ? Theme.ink : Theme.muted)
                    ZStack {
                        Circle()
                            .fill(day.isDone ? Theme.accent : Theme.hairline)
                        if day.isDone {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .transition(.scale(scale: 0.5).combined(with: .opacity))
                        }
                    }
                    .frame(width: 26, height: 26)
                    .overlay {
                        Circle().strokeBorder(Theme.ink.opacity(day.isToday && !day.isDone ? 0.35 : 0), lineWidth: 1.5)
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.label), \(day.isDone ? "practiced" : "not yet")\(day.isToday ? ", today" : "")")
            }
        }
        .animation(Motion.quick, value: week)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
