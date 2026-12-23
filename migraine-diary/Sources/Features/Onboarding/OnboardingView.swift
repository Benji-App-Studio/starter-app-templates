import SwiftData
import SwiftUI

/// Welcome, a reminder pre-prompt, region and consents, goals, then the privacy promise. Answers
/// land in `AppModel`; finishing opens the soft paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: OnboardingStep = .welcome
    @State private var region: Region?
    @State private var goals: [Goal] = []
    @State private var consents = Consents()

    var body: some View {
        VStack(spacing: 0) {
            if step != .welcome {
                OnboardingProgress(step: step, onBack: back)
                    .transition(.opacity)
            }
            ZStack {
                content
                    .id(step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxHeight: .infinity)
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: step)
        .sensoryFeedback(.impact(weight: .light), trigger: step)
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .welcome:
            WelcomeStep(onStart: advance)
        case .notifications:
            NotifyStep(onDone: advance)
        case .region:
            RegionStep(region: $region, consents: $consents, onContinue: saveRegion)
        case .goals:
            GoalsStep(goals: $goals, onContinue: saveGoals)
        case .privacy:
            PrivacyStep(onFinish: finish)
        }
    }

    private func advance() {
        if let next = step.next { step = next }
    }

    private func back() {
        if let previous = step.previous { step = previous }
    }

    private func saveRegion() {
        guard let region else { return }
        model.region = region
        model.reminders.ongoingOn = consents.closeReminder
        ItemCatalog.seedIfNeeded(in: context, region: region)
        ItemCatalog.applyRegion(region, in: context)
        advance()
    }

    private func saveGoals() {
        model.goals = goals
        advance()
    }

    private func finish() {
        model.onboardingDone = true
    }
}
