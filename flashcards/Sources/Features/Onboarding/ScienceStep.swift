import SwiftUI

struct ScienceStep: View {
    let next: () -> Void

    var body: some View {
        OnboardingPage(title: "Backed by research since 1885",
                       message: "Hermann Ebbinghaus measured how quickly we forget new facts. Without review, most are gone within days. Each well-timed review flattens the curve.") {
            Text("1885")
                .font(.system(size: 64, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
        } content: {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForgettingCurve()
                    .frame(height: 170)
                    .padding(Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                HStack(spacing: Theme.Spacing.md) {
                    legend(Theme.muted, "Without review")
                    legend(Theme.accent, "With spaced reviews")
                }
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: next)
        }
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Capsule().fill(color).frame(width: 14, height: 4)
            Text(text)
        }
    }
}
