import SwiftUI

/// Step 1: the emblem, then the goals. Nothing is chosen for you; any number can be picked, and Get
/// started lights up once one is.
struct GoalStep: View {
    let question: OnboardingQuestion
    let selection: Set<String>
    let onPick: (OnboardingOption) -> Void
    let onContinue: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathing = false

    var body: some View {
        StepScaffold(buttonTitle: "Get started", isEnabled: !selection.isEmpty, onButton: onContinue) {
            VStack(spacing: Theme.Spacing.md) {
                Image(decorative: "artGoal")
                    .resizable()
                    .scaledToFill()
                    .frame(width: Theme.Size.heroArt, height: Theme.Size.heroArt)
                    .clipShape(.circle)
                    .scaleEffect(breathing ? Motion.breathScale : 1)
                    .accessibilityHidden(true)
                Text(AppConfig.name.uppercased())
                    .font(Theme.Typeface.title2)
                    .tracking(4)
                    .foregroundStyle(Theme.ink)
                Text("Pelvic floor training for men, a few minutes a day.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            StepHeader(title: question.title, subtitle: question.subtitle)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(question.options) { option in
                    ChoiceRow(option: option, isSelected: selection.contains(option.id), showsCheck: true) { onPick(option) }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(Motion.breath.repeatForever(autoreverses: true)) { breathing = true }
        }
    }
}
