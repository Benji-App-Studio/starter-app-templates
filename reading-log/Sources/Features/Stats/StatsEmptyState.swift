import SwiftUI

/// Nothing to chart yet.
struct StatsEmptyState: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Mascot(pose: .sleep, size: Theme.Size.smallArt, breathes: true)
            Text("No reading yet")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            Text("Your charts fill in as you time your reading sessions.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.xl)
    }
}
