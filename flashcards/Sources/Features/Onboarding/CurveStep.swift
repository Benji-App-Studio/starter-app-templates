import SwiftUI

/// Five reviews and the gaps the General preset actually gives them, straight from the scheduler.
struct CurveStep: View {
    let next: () -> Void
    private let gaps = Scheduler.perfectRun(.general, reviews: 5)

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CenteredScroll(spacing: Theme.Spacing.xl) {
                Spacer(minLength: 0)
                Text("\(AppConfig.name) times every review, so cards stick for months")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                RepetitionHops(labels: gaps.map { Scheduler.shortLabel($0 * 86_400) })
                    .frame(height: 140)
                Text("Gaps after each \"Got it\" in the General preset.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Spacer(minLength: 0)
            }
            PrimaryButton(title: "Continue", action: next)
                .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.bottom, Theme.Spacing.md)
    }
}
