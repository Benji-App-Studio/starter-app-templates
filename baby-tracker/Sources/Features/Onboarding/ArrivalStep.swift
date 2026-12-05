import SwiftUI

struct ArrivalStep: View {
    let draft: OnboardingDraft
    let next: () -> Void

    var body: some View {
        QuestionLayout(title: "Is your baby here yet?",
                       subtitle: "We'll ask for a birthdate or a due date to match.",
                       isEnabled: draft.isBorn != nil, action: next) {
            AnswerCard(title: "Baby is here", detail: "Start logging feeds, sleep and diapers today.",
                       icon: "icon-baby", isOn: draft.isBorn == true) { draft.setArrival(true) }
            AnswerCard(title: "On the way", detail: "Get set up now and start when they arrive.",
                       icon: "icon-firsts", isOn: draft.isBorn == false) { draft.setArrival(false) }
        }
        .sensoryFeedback(.selection, trigger: draft.isBorn)
    }
}
