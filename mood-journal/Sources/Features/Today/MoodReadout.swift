import SwiftUI

/// The word under the dial and a hint below it. Centered: it is the screen's hero caption.
struct MoodReadout: View {
    let mood: Mood?
    var hint: String?

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            ZStack {
                // Reserves the height of a mood word, so nothing below moves when the first one appears.
                Text(Mood.great.label)
                    .font(Theme.Typeface.display)
                    .hidden()
                word
            }
                .font(mood == nil ? Theme.Typeface.heading : Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
            if let hint {
                Text(hint)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .animation(Motion.quick, value: mood)
        .accessibilityHidden(true)
    }

    private var word: some View {
        Text(mood?.label ?? "Slide to how you feel")
            .font(mood == nil ? Theme.Typeface.heading : Theme.Typeface.display)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .contentTransition(.opacity)
    }
}
