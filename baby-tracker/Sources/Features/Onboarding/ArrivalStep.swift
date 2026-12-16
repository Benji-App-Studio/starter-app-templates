import SwiftUI

/// Two answers that also move on: the filled one for a baby who is here, the outlined one for a baby on the way.
struct ArrivalStep: View {
    let draft: OnboardingDraft
    let next: () -> Void

    var body: some View {
        QuestionLayout(title: "Let's get started. Is your baby here yet?") {
            VStack(spacing: Theme.Spacing.md) {
                PrimaryButton(title: "My baby is here") { answer(true) }
                SecondaryButton(title: "We're expecting") { answer(false) }
            }
        }
        .sensoryFeedback(.selection, trigger: draft.isBorn)
    }

    private func answer(_ born: Bool) {
        draft.setArrival(born)
        next()
    }
}
