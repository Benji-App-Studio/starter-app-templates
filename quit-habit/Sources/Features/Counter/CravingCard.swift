import SwiftUI

/// The second elevated surface: the way into the breathing minute, with "I slipped" beneath it.
struct CravingCard: View {
    let onCraving: () -> Void
    let onSlip: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("A craving?")
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                Text("Give it one minute of slow breathing, then log that it passed.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.xxs)
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: "I have a craving", systemImage: "wind", action: onCraving)
                QuietButton(title: "I slipped", action: onSlip)
            }
        }
        .padding(Theme.Spacing.card)
        .elevated()
    }
}
