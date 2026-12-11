import SwiftUI

/// The fifteen onboarding steps. The welcome, building and trial steps are full screens; the
/// eleven questions between them are one continuous chat with Noa.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            switch model.chatStep {
            case .welcome:
                WelcomeStep { model.chatStep = .intro }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            case .building:
                BuildingStep()
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            case .trial:
                TrialStep()
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            default:
                ChatScreen()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.chatStep.isChat)
        .animation(Motion.screen, value: model.chatStep == .trial)
    }
}
