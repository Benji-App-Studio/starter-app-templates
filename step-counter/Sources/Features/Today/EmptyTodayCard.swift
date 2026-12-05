import SwiftUI

/// Shown until the first steps arrive. On a phone that cannot count (the simulator), it points to sample data.
struct EmptyTodayCard: View {
    let canCount: Bool
    let openSettings: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Mascot(pose: .rest, size: Theme.Size.mascotSmall)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(canCount ? "Waiting for your first steps" : "No step sensor here")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(canCount
                     ? "Carry your phone and Stridely fills in as you walk. Pull down to refresh."
                     : "This device can't count steps. Load sample data in Settings to explore Stridely.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if !canCount {
                    Button("Open Settings", action: openSettings)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .frame(minHeight: Theme.Size.tap)
                }
            }
        }
        .card()
    }
}
