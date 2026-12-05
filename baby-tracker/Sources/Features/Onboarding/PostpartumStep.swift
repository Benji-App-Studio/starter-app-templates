import SwiftUI

struct PostpartumStep: View {
    let draft: OnboardingDraft
    let next: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        QuestionLayout(title: "Track postpartum health for yourself?",
                       subtitle: "Hydration, meals, mood, rest and a journal, on a profile of your own.",
                       isEnabled: draft.wantsPostpartum != nil, action: next) {
            AnswerCard(title: "Yes, please", detail: "Add my own profile next to the baby's.",
                       icon: "icon-tea", isOn: draft.wantsPostpartum == true) { choose(true) }
            AnswerCard(title: "Not now", detail: "You can turn it on later in Account.",
                       icon: "icon-rest", isOn: draft.wantsPostpartum == false) { choose(false) }
        }
        .sensoryFeedback(.selection, trigger: draft.wantsPostpartum)
    }

    private func choose(_ yes: Bool) {
        draft.wantsPostpartum = yes
        model.tracksPostpartum = yes
    }
}
