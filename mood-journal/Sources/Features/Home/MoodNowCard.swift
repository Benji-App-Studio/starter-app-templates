import SwiftUI

/// "How are you feeling?" at the top of Home: one tap on a face opens the mood card with that mood
/// already set. Once today has a card, the line under the title says the last one.
struct MoodNowCard: View {
    /// Today's newest mood card, if there is one.
    let latest: CheckIn?
    let pick: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(latest == nil ? "How are you feeling?" : "How are you feeling now?")
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(line)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.opacity)
            }
            MoodFaces(pick: pick)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .animation(Motion.quick, value: latest?.id)
    }

    private var line: String {
        guard let latest else { return "Tap a face. It takes less than a minute." }
        return "\(latest.moodValue.word) at \(latest.date.formatted(date: .omitted, time: .shortened))"
    }
}
