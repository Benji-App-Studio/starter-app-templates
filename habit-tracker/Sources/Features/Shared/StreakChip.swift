import SwiftUI

/// A warm chip with a flame: the one place the streak color carries meaning on Today.
struct StreakChip: View {
    let text: String

    var body: some View {
        Label {
            Text(text)
                .font(Theme.Typeface.captionStrong)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
        } icon: {
            Image(systemName: "flame.fill")
                .foregroundStyle(Theme.streak)
        }
        .labelStyle(ChipLabelStyle())
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.streakSoft, in: .capsule)
    }
}
