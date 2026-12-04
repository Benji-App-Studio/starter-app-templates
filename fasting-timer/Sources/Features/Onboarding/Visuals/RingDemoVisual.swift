import SwiftUI

/// The fasting ring filling to show what the timer looks like, with the stage icons around it.
struct RingDemoVisual: View {
    var body: some View {
        DrawOnAppear(animation: .smooth(duration: 1.2)) { amount in
            StageRing(progress: 0.72 * amount, goalHours: 16, size: Theme.Size.demoRing) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(FastStage.stage(atHours: 16 * 0.72 * amount).title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accent)
                        .contentTransition(.opacity)
                    Text("11:30:00")
                        .font(Theme.Typeface.stat.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.xl)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("A fasting ring, about three quarters full")
    }
}
