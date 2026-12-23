import SwiftUI

/// Yes or No, and either one moves on. No skips the parent activities.
struct PostpartumStep: View {
    let draft: OnboardingDraft
    let next: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        QuestionLayout(title: "Do you want to track postpartum health for yourself?") {
            VStack(spacing: Theme.Spacing.md) {
                PrimaryButton(title: "Yes") { choose(true) }
                SecondaryButton(title: "No") { choose(false) }
            }
        }
        .sensoryFeedback(.selection, trigger: draft.wantsPostpartum)
    }

    private func choose(_ yes: Bool) {
        draft.wantsPostpartum = yes
        model.tracksPostpartum = yes
        next()
    }
}
