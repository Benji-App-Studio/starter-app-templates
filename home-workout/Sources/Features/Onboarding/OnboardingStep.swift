import Foundation

/// The onboarding screens in the reference order. The paywall (steps 9 and 10) sits between the
/// two parts and is shown by `RootView`.
enum OnboardingStep: Int, CaseIterable, Identifiable {
    case welcome = 1, goal, partner, level, limitations, days, reminder, notifications
    case name = 11, building, health, ready

    enum Part {
        case intro, finish
    }

    static let total = 14

    var id: Int { rawValue }

    var part: Part { rawValue <= 8 ? .intro : .finish }

    static func steps(in part: Part) -> [OnboardingStep] {
        allCases.filter { $0.part == part }
    }
}
