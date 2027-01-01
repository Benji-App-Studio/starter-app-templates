import SwiftUI

/// The last seven days as faces, and how the week felt in one line.
struct MoodWeek: View {
    let moods: [MoodEntry]
    let today: Day
    let open: () -> Void

    var body: some View {
        let feel = WeekFeel(moods, today: today)
        Button(action: open) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(feel?.title ?? "How your week felt")
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                        Text(feel?.message ?? "Tap a face at the end of Today to start.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: "chevron.right")
                        .font(Theme.Typeface.captionStrong)
                        .foregroundStyle(Theme.secondary)
                }
                HStack(spacing: 0) {
                    ForEach((0..<7).reversed(), id: \.self) { back in
                        let day = today - back
                        let mood = moods.first { Day($0.date) == day }?.mood
                        VStack(spacing: 5) {
                            if let mood {
                                StampIcon(icon: mood.asset, ink: mood.ink, size: 34)
                            } else {
                                LevelDot(level: nil, ink: Theme.ghost, size: 34)
                            }
                            Text(Weekdays.letter(day.weekday))
                                .font(Theme.Typeface.micro)
                                .foregroundStyle(back == 0 ? Theme.accent : Theme.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
            }
            .card()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Moods")
        .accessibilityValue(feel.map { "\($0.title). \($0.message)" } ?? "Nothing logged this week")
    }
}
