import Foundation

extension GameKind {
    /// "Skills you boost" on the game page: the same skills as `skills`, each with a line on what
    /// it is for.
    var boosts: [SkillBoost] {
        switch self {
        case .flashGrid: [
            SkillBoost(title: "Visual memory", detail: "Hold a picture of where things were after they disappear.", symbol: "eye.fill"),
            SkillBoost(title: "Working memory", detail: "Keep several items in mind while you act on them.", symbol: "square.stack.3d.up.fill"),
            SkillBoost(title: "Concentration", detail: "Stay with one task while the grid grows.", symbol: "scope"),
        ]
        case .swiftMatch: [
            SkillBoost(title: "Processing speed", detail: "Take in what you see and decide faster.", symbol: "bolt.fill"),
            SkillBoost(title: "Short-term memory", detail: "Remember the last card while the next one arrives.", symbol: "clock.arrow.circlepath"),
            SkillBoost(title: "Reaction time", detail: "Answer the moment you know, without second-guessing.", symbol: "hand.tap.fill"),
        ]
        case .inkClash: [
            SkillBoost(title: "Selective attention", detail: "Notice what matters and ignore what doesn't.", symbol: "eye.fill"),
            SkillBoost(title: "Impulse control", detail: "Hold back the first answer when it's the wrong one.", symbol: "hand.raised.fill"),
            SkillBoost(title: "Focus", detail: "Keep your mind on the task until the clock runs out.", symbol: "scope"),
        ]
        case .numberRush: [
            SkillBoost(title: "Mental arithmetic", detail: "Work sums out in your head, no paper needed.", symbol: "plus.forwardslash.minus"),
            SkillBoost(title: "Speed", detail: "Get to the right answer a little quicker each round.", symbol: "bolt.fill"),
            SkillBoost(title: "Number sense", detail: "Feel whether an answer is about right before you work it out.", symbol: "number"),
        ]
        case .unscramble: [
            SkillBoost(title: "Vocabulary", detail: "Bring the words you know to mind more easily.", symbol: "textformat.abc"),
            SkillBoost(title: "Spelling", detail: "See how letters fit together into words.", symbol: "character.cursor.ibeam"),
            SkillBoost(title: "Flexible thinking", detail: "Try another order when the first one doesn't work.", symbol: "arrow.triangle.2.circlepath"),
        ]
        case .nextInLine: [
            SkillBoost(title: "Pattern finding", detail: "Spot the rule hiding in a row of numbers.", symbol: "chart.line.uptrend.xyaxis"),
            SkillBoost(title: "Reasoning", detail: "Test an idea against every step before you commit.", symbol: "brain.head.profile"),
            SkillBoost(title: "Number sense", detail: "See how numbers grow, shrink and repeat.", symbol: "number"),
        ]
        }
    }
}
