import SwiftUI

/// One card and the days it comes back, straight from the scheduler. The path is drawn from review to
/// review, and each gap is longer than the last.
struct CurveStep: View {
    @State private var progress = 0.0

    private let gaps = Scheduler.perfectRun(.general, reviews: 4)

    var body: some View {
        OnboardingPage(title: "Each “Got it” makes the next gap longer",
                       message: "Miss a card and it is back in ten minutes.") {
            VStack(spacing: Theme.Spacing.xl) {
                RepetitionHops(labels: gaps.map { Scheduler.shortLabel($0 * 86_400) }, progress: progress)
                    .frame(height: 170)
                Text("Five looks at a card, over \(Int(gaps.reduce(0, +).rounded())) days.")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
        }
        .task {
            try? await Task.sleep(for: Motion.beforeMoment)
            withAnimation(Motion.draw) { progress = 1 }
        }
    }
}
