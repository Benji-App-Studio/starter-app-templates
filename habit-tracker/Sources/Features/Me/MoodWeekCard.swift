import SwiftUI

/// The last seven days' moods: weekday letters over the face, or a dashed ring with the date
/// where none was logged, under a Moods · View › header.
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
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            Divider()
            HStack(spacing: 0) {
                ForEach(days, id: \.self) { day in
                    let mood = moods.first { DayMath.daysBetween($0.date, day) == 0 }?.mood
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(Weekdays.letter(DayMath.weekday(day)))
                            .font(Theme.Typeface.captionStrong)
                            .foregroundStyle(Theme.ink)
                        Group {
                            if let mood {
                                Image(mood.asset).resizable().scaledToFit()
                            } else {
                                Text(day.formatted(.dateTime.day()))
                                    .font(Theme.Typeface.captionStrong)
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.ink)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .overlay(Circle().stroke(Theme.muted.opacity(0.5), style: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash)))
                            }
                        }
                        .frame(width: Theme.Size.dayCircle + Theme.Spacing.xxs, height: Theme.Size.dayCircle + Theme.Spacing.xxs)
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
