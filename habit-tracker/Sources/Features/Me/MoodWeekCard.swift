import SwiftUI

/// The last seven days' moods as faces (an empty dot where none was logged), with View ›.
struct MoodWeekCard: View {
    let moods: [MoodEntry]
    let open: () -> Void

    var body: some View {
        let today = DayMath.startOfDay(.now)
        let days = (0..<7).reversed().map { DayMath.addDays(today, -$0) }
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Moods").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                Spacer()
                Button(action: open) {
                    HStack(spacing: Theme.Spacing.xxs) {
                        Text("View")
                        Image(systemName: "chevron.right")
                    }
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            HStack(spacing: 0) {
                ForEach(days, id: \.self) { day in
                    let mood = moods.first { DayMath.daysBetween($0.date, day) == 0 }?.mood
                    VStack(spacing: Theme.Spacing.xxs) {
                        Group {
                            if let mood {
                                Image(mood.asset).resizable().scaledToFit()
                            } else {
                                Circle().fill(Theme.track).padding(Theme.Spacing.xs)
                            }
                        }
                        .frame(width: Theme.Size.moodFaceSmall + Theme.Spacing.xxs, height: Theme.Size.moodFaceSmall + Theme.Spacing.xxs)
                        Text(Weekdays.letter(DayMath.weekday(day)))
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Weekdays.full(DayMath.weekday(day)))
                    .accessibilityValue(mood?.title ?? "No mood")
                }
            }
        }
        .card()
    }
}
