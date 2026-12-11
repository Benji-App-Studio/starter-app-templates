import SwiftUI

/// Step 7: what a few minutes a day can do, as three illustrated points.
struct BenefitsStep: View {
    let next: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    var body: some View {
        StepLayout(title: OnboardingConfig.benefitsTitle) {
            VStack(spacing: Theme.Spacing.lg) {
                ForEach(Array(OnboardingConfig.benefits.enumerated()), id: \.offset) { index, benefit in
                    BenefitRow(art: benefit.art, title: benefit.title, detail: benefit.detail)
                        .padding(Theme.Spacing.md)
                        .background(Theme.Pastel.at(index), in: .rect(cornerRadius: Theme.Radius.card))
                        .opacity(isShown ? 1 : 0)
                        .offset(y: isShown || reduceMotion ? 0 : Motion.rise)
                        .animation(Motion.staggered(index), value: isShown)
                }
            }
        } actions: {
            PrimaryButton(title: "Continue", action: next)
        }
        .onAppear { isShown = true }
    }
}
