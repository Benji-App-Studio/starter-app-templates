import SwiftUI

/// The PRO gate over the longer spans: Quill, a line on what is behind it, and the way in.
struct StatsLock: View {
    let action: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Mascot(pose: .chart, size: Theme.Size.smallArt)
            Text("Unlock your progress")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            Text("Gain insights into your progress with stats like total reading time, speed, average ratings, and more!")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            Button(action: action) {
                Label("See your stats", systemImage: "lock.fill")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.accent, in: .capsule)
            }
            .buttonStyle(PrimaryPressStyle())
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(Theme.surface.opacity(0.92), in: .rect(cornerRadius: Theme.Radius.card))
        .padding(Theme.Spacing.md)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}
