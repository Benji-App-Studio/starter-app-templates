import SwiftUI

struct ScienceStep: View {
    @State private var progress = 0.0

    var body: some View {
        OnboardingPage(title: "Known since 1885",
                       message: "That year Hermann Ebbinghaus measured how fast we forget, and how reviews stop it.") {
            VStack(spacing: Theme.Spacing.lg) {
                ForgettingCurve(progress: progress)
                    .frame(height: 170)
                    .padding(.horizontal, Theme.Spacing.xs)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    legend(Theme.accent, "With reviews at the right time")
                    legend(Theme.muted, "Without reviews")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text("“Memory: A Contribution to Experimental Psychology”, 1885. The chart shows the idea, not his numbers.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .task {
            try? await Task.sleep(for: Motion.beforeMoment)
            withAnimation(Motion.draw) { progress = 1 }
        }
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Capsule().fill(color).frame(width: 18, height: 4)
            Text(text)
        }
        .font(Theme.Typeface.callout)
        .foregroundStyle(Theme.ink)
    }
}
