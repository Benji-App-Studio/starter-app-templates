import Observation
import SwiftUI

/// The onboarding's own state: where it is, how it got there (for Back), and the answers that are
/// only written at the end (the period dates). Everything else goes straight to `AppModel`.
@Observable
final class OnboardingState {
    private(set) var step: OnboardingStep = .splash
    private var history: [OnboardingStep] = []
    /// Period days tapped on the last two steps.
    var periodDays: Set<Date> = []
    /// True right after a purchase on the paywall step, for the "You're all set" banner.
    var justPurchased = false

    var canGoBack: Bool { !history.isEmpty && step != .periodLength }

    func go(to next: OnboardingStep) {
        history.append(step)
        step = next
    }

    func back() {
        guard let previous = history.popLast() else { return }
        step = previous
    }

    /// The step after `step`. "No" to cramps skips the pain-relief offer, and a subscriber (who
    /// deleted their data and is starting over) skips the paywall.
    func next(after step: OnboardingStep, model: AppModel) -> OnboardingStep? {
        var candidate = OnboardingStep(rawValue: step.rawValue + 1)
        if candidate == .painRelief, model.answer(AnswerKey.cramps) == "no" {
            candidate = .pms
        }
        if candidate == .paywall, model.entitled {
            candidate = .periodLength
        }
        return candidate
    }
}
