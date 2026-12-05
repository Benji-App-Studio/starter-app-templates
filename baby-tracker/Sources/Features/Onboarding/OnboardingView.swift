import SwiftData
import SwiftUI

/// Welcome, eight short questions and a letter. Back steps through the same path the answers took.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var draft = OnboardingDraft()

    var body: some View {
        VStack(spacing: 0) {
            if draft.step.isQuestion {
                OnboardingHeader(progress: draft.step.progress) { go(draft.previous(model: model)) }
                    .transition(.opacity)
            }
            ZStack {
                content
                    .id(draft.step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxHeight: .infinity, alignment: .top)
        }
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
            ActivitiesStep(title: "What would you like to track for your baby?",
                           subtitle: "You can change these any time from the Activity tab.",
                           activities: TrackedActivity.baby) { go(draft.next(model: model)) }
        case .postpartum:
            PostpartumStep(draft: draft) { go(draft.next(model: model)) }
        case .parentActivities:
            ActivitiesStep(title: "What do you want to track for yourself?",
                           subtitle: "Recovery is part of the story too. These live on your own profile.",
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
