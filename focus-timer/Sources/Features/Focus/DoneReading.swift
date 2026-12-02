import SwiftUI

/// On the cap of a finished dial: a check and the minutes that were saved.
struct DoneReading: View {
    let minutes: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "checkmark")
                .font(Theme.Typeface.title.weight(.bold))
                .foregroundStyle(Theme.breakTone)
                .accessibilityHidden(true)
            Text(TimeFormat.minutes(minutes))
                .font(Theme.Typeface.numeral)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.savedFit)
        }
    }
}
