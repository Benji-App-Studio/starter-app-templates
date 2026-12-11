import Foundation

/// The fifteen onboarding steps, in the reference's order: a welcome screen, Noa's chat with eleven
/// questions, the program being built and the trial timeline.
enum ChatStep: Int, CaseIterable, Comparable {
    case welcome, intro, goal, startFocus, familiarity, flexibility, routine, exercise, birthDate,
         preferences, sleep, water, sex, building, trial

    static func < (lhs: ChatStep, rhs: ChatStep) -> Bool { lhs.rawValue < rhs.rawValue }

    /// 1 to 15, for the progress bar.
    var number: Int { rawValue + 1 }

    var next: ChatStep? { ChatStep(rawValue: rawValue + 1) }
    var previous: ChatStep? { ChatStep(rawValue: rawValue - 1) }

    /// Steps shown as chat messages. The others are full screens.
    var isChat: Bool { self != .welcome && self != .building && self != .trial }

    /// What Noa says before the answers appear.
    var question: [String] {
        switch self {
        case .welcome, .building, .trial: []
        case .intro:
            ["Hi, I'm Noa, your stretching coach.",
             "I'll ask a few quick questions, then build a program that fits your body and your day."]
        case .goal: ["What is your main goal?"]
        case .startFocus: ["Where would you like to start?"]
        case .familiarity: ["How familiar are you with stretching?"]
        case .flexibility: ["How flexible are you right now?"]
        case .routine: ["What does a typical day look like for you?"]
        case .exercise: ["How often do you exercise?"]
        case .birthDate: ["When were you born? It helps me pick comfortable hold times."]
        case .preferences: ["What else do you enjoy? Pick all that apply."]
        case .sleep: ["How many hours do you usually sleep?"]
        case .water: ["How much water do you drink in a day?"]
        case .sex: ["Last one. What is your gender?"]
        }
    }

    /// What Noa says after the answer, before the next question.
    var reply: [String] {
        switch self {
        case .startFocus:
            ["Good pick. A few minutes of stretching a day eases stiffness and helps you move more freely."]
        case .flexibility:
            ["Wherever you are today is the right place to start. Flexibility grows with practice, at any age."]
        case .routine:
            ["Thanks. Just a few more questions."]
        case .preferences:
            ["Stretching pairs well with all of these. Short and often beats long and rare, so let's make it a habit."]
        case .water:
            ["Almost there. Your program is nearly ready."]
        default: []
        }
    }
}
