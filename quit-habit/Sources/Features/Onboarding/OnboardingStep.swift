import Foundation

/// Every onboarding page, in the reference order. `OnboardingFlow` decides which ones a person sees.
enum OnboardingStep: Hashable, CaseIterable {
    case welcome, chatIntro, chatProgram, chatSteps, chatDuo
    case name, identity, birthYear, reason, fears, reassurance
    case timing, quitDate, stayQuit, startedAge, tries, lastChallenge, circle
    case perDay, perPack, packCost, theme, keepProgress, yearValue, freshStart, loader, paywall, winningTrial

    /// Quiz pages share the mascot-and-bubble layout and show the progress bar.
    var isQuiz: Bool {
        switch self {
        case .name, .identity, .birthYear, .reason, .fears, .timing, .quitDate, .startedAge, .tries, .lastChallenge, .perDay, .perPack, .packCost:
            true
        default:
            false
        }
    }

    /// The questionnaire stretch, from the name to the pack price, shows the bar at the top edge,
    /// including the pages between questions.
    var showsProgress: Bool {
        isQuiz || self == .reassurance || self == .stayQuit || self == .circle
    }

    /// Pages drawn over the daytime hills art. The art doesn't change with the appearance, so these
    /// pages (and the Back bar above them) always use the light scheme to keep text readable on it.
    var isIllustratedScene: Bool {
        switch self {
        case .welcome, .chatIntro, .chatProgram, .chatSteps, .chatDuo, .yearValue, .loader: true
        default: false
        }
    }

    /// Pages with no Back: the first page, the automatic loader and everything after the plan is made.
    var allowsBack: Bool {
        switch self {
        case .welcome, .freshStart, .loader, .paywall, .winningTrial: false
        default: true
        }
    }
}
