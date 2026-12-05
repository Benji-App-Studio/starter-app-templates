import Foundation

/// The onboarding, in the reference's order: 22 steps, with the soft paywall before the cycle
/// questions. Sign-in, the partner question and the partner preview are left out (no accounts and no
/// server in this app).
enum OnboardingStep: Int, CaseIterable, Hashable {
    case splash, welcome, goal, birthYear, regular, unexpected, notifications, cramps, painRelief, pms,
         birthControl, weCanHelp, building, ready, theme, buddy, display, paywall,
         periodLength, cycleLength, lastPeriod, morePeriods

    /// Splash, welcome, the loader and the paywall draw their own chrome.
    var showsHeader: Bool {
        switch self {
        case .splash, .welcome, .building, .paywall: false
        default: true
        }
    }

    /// The top-right link: "Skip" on questions, "Later" on the home customisation steps.
    var skipTitle: String? {
        switch self {
        case .theme, .buddy, .display: "Later"
        case .goal, .ready: nil
        default: "Skip"
        }
    }

    /// Progress across the steps that show the header.
    var progress: Double {
        let total = Double(OnboardingStep.allCases.count - 1)
        return Double(rawValue) / total
    }
}
