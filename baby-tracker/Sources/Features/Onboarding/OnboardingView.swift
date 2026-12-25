import SwiftData
import SwiftUI

/// Welcome, seven short questions and a letter. Back steps through the same path the answers took.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var draft = OnboardingDraft()

    var body: some View {
        ZStack {
            content
                .id(draft.step)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .environment(\.onboardingBack, draft.step.isQuestion ? OnboardingBack { go(draft.previous(model: model)) } : nil)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.step, value: draft.step)
        .sensoryFeedback(.impact(weight: .light), trigger: draft.step)
    }

    @ViewBuilder private var content: some View {
        switch draft.step {
        case .welcome:
            OnboardingWelcome { go(.arrival) }
        case .arrival:
            ArrivalStep(draft: draft) { go(draft.next(model: model)) }
        case .aboutYou:
            AboutYouStep(draft: draft) { go(draft.next(model: model)) }
        case .baby:
            BabyStep(draft: draft) { go(draft.next(model: model)) }
        case .babyActivities:
            ActivitiesStep(title: "What baby activities do you want to track?",
                           subtitle: "Not sure? You can turn activities on and off any time from the Activity tab.",
                           activities: TrackedActivity.baby) { go(draft.next(model: model)) }
        case .postpartum:
            PostpartumStep(draft: draft) { go(draft.next(model: model)) }
        case .parentActivities:
            ActivitiesStep(title: "What do you want to track for yourself?",
                           subtitle: "Your own tracking lives on a profile of your own. Turn activities on and off whenever you like.",
                           activities: TrackedActivity.parent) { go(draft.next(model: model)) }
        case .notifications:
            NotificationsStep(babyName: draft.babies.first?.trimmedName ?? "") { go(draft.next(model: model)) }
        case .letter:
            WelcomeLetter(name: model.parentName, subscribed: model.entitled) { draft.finish(model: model, context: context) }
        }
    }

    private func go(_ step: OnboardingStep?) {
        guard let step else { return }
        draft.step = step
    }
}
