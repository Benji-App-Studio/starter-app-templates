import Foundation

enum OnboardStep: Hashable {
    case splash, welcome, goal, languages, level, focus, help, makeCard, starterDeck, stat
    case habitsIntro, habit(Int), curve, science, privacy, notify, loader

    /// Splash, welcome and the loader have no progress bar or back button.
    var showsHeader: Bool {
        switch self {
        case .splash, .welcome, .loader: false
        default: true
        }
    }

    /// The order for one goal. The language questions only appear for "Learn languages".
    static func flow(goal: String?) -> [OnboardStep] {
        var steps: [OnboardStep] = [.splash, .welcome, .goal]
        if goal == "languages" { steps += [.languages, .level, .focus] }
        steps += [.help, .makeCard, .starterDeck, .stat, .habitsIntro]
        steps += OnboardingConfig.habits.indices.map { .habit($0) }
        steps += [.curve, .science, .privacy, .notify, .loader]
        return steps
    }
}
