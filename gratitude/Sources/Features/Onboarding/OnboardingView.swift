import SwiftUI

/// The launch quote, then nine steps. Every answer is saved to `AppModel` as it is given and shows up
/// in the app: the name in the journal title, the focuses in the prompts, the times in Reminders.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsQuote = true
    @State private var step: OnboardingStep = .welcome

    var body: some View {
        ZStack {
            Backdrop()
            if showsQuote {
                LaunchQuote { showsQuote = false }
                    .transition(.opacity)
            } else {
                VStack(spacing: 0) {
                    if step != .welcome {
                        OnboardingHeader(progress: step.progress) { goBack() }
                            .transition(.opacity)
                            .zIndex(1)
                    }
                    page
                        .id(step)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .animation(Motion.screen, value: step)
        .animation(Motion.screen, value: showsQuote)
    }

    @ViewBuilder private var page: some View {
        switch step {
        case .welcome: WelcomeStep { go(to: .privacy) }
        case .privacy: PrivacyStep { go(to: .name) }
        case .name: NameStep { go(to: .newcomer) }
        case .newcomer: NewcomerStep { go(to: .reasons) }
        case .reasons: ReasonsStep { go(to: .focus) }
        case .focus: FocusStep { go(to: .benefits) }
        case .benefits: BenefitsStep { go(to: .reminders) }
        case .reminders: RemindersStep { go(to: .ready) }
        case .ready: ReadyStep { model.onboardingDone = true }
        }
    }

    private func go(to next: OnboardingStep) {
        step = next
    }

    private func goBack() {
        if let previous = step.previous { step = previous }
    }
}
