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
    var question: [CoachMessage] {
        switch self {
        case .welcome, .building, .trial: []
        case .intro:
            [.text("Hi, I'm Noa, your stretching coach."),
             .art("noa-cheer"),
             .text("I'll ask a few quick questions, then build a program that fits your body and your day."),
             .text("Let's get to know each other.")]
        case .goal: [.text("What is your main goal?")]
        case .startFocus: [.text("Where would you like to start?")]
        case .familiarity: [.text("How familiar are you with stretching?")]
        case .flexibility: [.text("How flexible are you right now?")]
        case .routine: [.text("What does a typical day look like for you?")]
        case .exercise: [.text("How often do you exercise?")]
        case .birthDate: [.text("When were you born? It helps me pick comfortable hold times.")]
        case .preferences: [.text("What else do you enjoy? Pick all that apply.")]
        case .sleep: [.text("How many hours do you usually sleep?")]
        case .water: [.text("How much water do you drink in a day?")]
        case .sex: [.text("Last one. What is your gender?")]
        }
    }

    /// What Noa says after the answer, before the next question.
    var reply: [CoachMessage] {
        switch self {
        case .goal:
            [.text("Great goal. A little stretching each day moves you toward it.")]
        case .startFocus:
            [.fact("Stretching helps your whole body",
                   "Flexibility fades when we don't use it, and stiffness turns into aches. A few minutes a day keeps muscles long and joints moving."),
             .art("noa-forward-fold")]
        case .flexibility:
            [.fact("You can do this",
                   "Flexibility grows with practice, at any age. Wherever you start today, short daily sessions add up."),
             .art("noa-cobra")]
        case .routine:
            [.text("Thanks. A few more questions, and each one helps me fit your program to you.")]
        case .birthDate:
            [.text("Thank you. I'll keep the holds comfortable for you.")]
        case .preferences:
            [.fact("Make stretching a habit",
                   "Stretching pairs well with all of these. Short and often beats long and rare, so a few minutes a day is the goal."),
             .art("noa-pigeon")]
        case .water:
            [.text("While we were chatting, your program came together. It's almost ready.")]
        default: []
        }
    }
}
