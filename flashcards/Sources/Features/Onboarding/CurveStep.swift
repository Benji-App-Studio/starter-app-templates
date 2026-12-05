import SwiftUI

/// Five reviews and the gaps the General preset actually gives them, straight from the scheduler.
struct CurveStep: View {
    let next: () -> Void
    private let gaps = Scheduler.perfectRun(.general, reviews: 5)

    var body: some View {
        OnboardingPage(title: "Five reviews, months of memory",
                       message: "Each time you get a card right, it waits longer before coming back.") {
            EmptyView()
        } content: {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                RepetitionHops(labels: gaps.map { Scheduler.shortLabel($0 * 86_400) })
                    .frame(height: 150)
                    .padding(Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                Text("Gaps from the General preset after each \"Got it\": \(gaps.map { Scheduler.shortLabel($0 * 86_400) }.formatted()).")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: next)
        }
    }
}
