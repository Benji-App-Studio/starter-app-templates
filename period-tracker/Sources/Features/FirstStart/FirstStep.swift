import Foundation

/// The pages of the first start, in order. Each answer changes the flower, the words, the pages or a limit. To leave a page
/// out, take its line away here and in `OnboardingView.question`.
enum FirstStep: Int, CaseIterable {
    case welcome, goal, dates, length, regular, hormones, before, birth, reminders, flower

    /// What the dates say already is not asked, and nothing about cycles in a pregnancy.
    static func steps(goal: Goal, finishedCycles: Int) -> [FirstStep] {
        allCases.filter { step in
            switch step {
            case .length: goal != .pregnancy && finishedCycles == 0
            case .regular: goal != .pregnancy && finishedCycles < 3
            case .hormones, .before: goal != .pregnancy
            default: true
            }
        }
    }

    /// How tall the plant is on this page: first a seed in the earth.
    var growth: Double {
        switch self {
        case .welcome: 0
        case .goal: 0.34
        case .dates: 0.70
        case .length: 0.76
        case .regular: 0.81
        case .hormones: 0.86
        case .before: 0.91
        case .birth: 0.95
        case .reminders: 0.98
        case .flower: 1
        }
    }
    var bud: Double { self == .welcome || self == .goal ? 0 : self == .flower ? 1 : 0.55 + growth * 0.42 }
}
