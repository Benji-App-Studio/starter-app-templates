import SwiftData
import SwiftUI

/// The last thing on Today: one tap says how the day feels, and the sheet asks for the reason.
struct MoodStrip: View {
    let today: Day

    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @State private var picked: Mood?

    private var latest: MoodEntry? { moods.first { Day($0.date) == today } }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(latest.map { "Today feels \($0.mood.title.lowercased())" } ?? "How does today feel?")
                .font(Theme.Typeface.name)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
            HStack(spacing: 0) {
                ForEach(Mood.allCases) { mood in
                    Button { picked = mood } label: {
                        StampIcon(icon: mood.asset, ink: mood.ink, size: Theme.Size.face)
                            .opacity(latest == nil || latest?.mood == mood ? 1 : Theme.Opacity.disabled)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle(depth: 0.88))
                    .accessibilityLabel(mood.title)
                    .accessibilityAddTraits(latest?.mood == mood ? .isSelected : [])
                }
            }
            .padding(.horizontal, -Theme.Spacing.xxs)
        }
        .card()
        .sheet(item: $picked) { MoodPickerSheet(mood: $0) }
    }
}
