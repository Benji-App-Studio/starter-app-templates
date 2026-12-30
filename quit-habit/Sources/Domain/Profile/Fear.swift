import Foundation

/// Fears and concerns about quitting (multi-select). Each one gets a reassurance card.
nonisolated enum Fear: String, Codable, CaseIterable, Identifiable, Sendable {
    case weightGain, cravings, stress, lowMood, focus, withdrawal, social, failure

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weightGain: "Weight gain"
        case .cravings: "Strong cravings"
        case .stress: "More stress"
        case .lowMood: "Feeling low"
        case .focus: "Losing focus"
        case .withdrawal: "Withdrawal symptoms"
        case .social: "Missing out on social moments"
        case .failure: "Failing again"
        }
    }

    var art: Art {
        switch self {
        case .weightGain: .exFruit
        case .cravings: .exTarget
        case .stress: .exMug
        case .lowMood: .weatherPartsun
        case .focus: .exBrain
        case .withdrawal: .exCompass
        case .social: .circleCampfire
        case .failure: .exPath
        }
    }

    /// The reassurance card copy: routine and practical help, no medical claims.
    var reassurance: String {
        switch self {
        case .weightGain: "New routines around meals and snacks help a lot. The Explore tab has simple ideas for the moments you used to smoke."
        case .cravings: "Cravings come in waves and pass. Log each one you get through and watch the count grow."
        case .stress: "You'll build a toolbox of breathing exercises and small rituals that you can reach in two taps."
        case .lowMood: "A daily check-in takes a minute and shows how your mood moves over the weeks, good days included."
        case .focus: "Short breathing breaks give your day the pauses cigarettes used to fill."
        case .withdrawal: "Knowing what to expect makes it easier. Your plan breaks the first weeks into small steps."
        case .social: "Plan ahead for evenings out. A memory or a quick note afterwards turns each one into a win."
        case .failure: "A slip is part of many journeys. Log it, keep what you've learned, and carry on."
        }
    }

    var kicker: String {
        switch self {
        case .weightGain: "Eat well, feel well"
        case .cravings: "Every wave passes"
        case .stress: "Calm in two taps"
        case .lowMood: "See the good days"
        case .focus: "Better pauses"
        case .withdrawal: "One step at a time"
        case .social: "Enjoy every moment"
        case .failure: "Progress, not perfection"
        }
    }
}
