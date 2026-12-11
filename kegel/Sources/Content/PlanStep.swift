import Foundation

/// The six steps of today's plan, in the order the Plan tab shows them.
enum PlanStep: String, CaseIterable, Identifiable, Sendable {
    case guide, muscleTest, quiz, sessions, core, breathing

    var id: String { rawValue }

    var title: String {
        switch self {
        case .guide: "How are Kegels done?"
        case .muscleTest: "Find the right muscle"
        case .quiz: "Knowledge check"
        case .sessions: "Kegel sessions"
        case .core: "5 core exercises"
        case .breathing: "Diaphragmatic breathing"
        }
    }

    var subtitle: String {
        switch self {
        case .guide: "Two minutes on what to squeeze and how."
        case .muscleTest: "A quick check that you are lifting the right muscle."
        case .quiz: "Four questions on the Kegel method."
        case .sessions: "Up to three short sessions. The third is optional."
        case .core: "Glutes, core and hips back up your pelvic floor."
        case .breathing: "Slow belly breaths to release tension."
        }
    }

    var symbol: String {
        switch self {
        case .guide: "questionmark.bubble"
        case .muscleTest: "scope"
        case .quiz: "checklist"
        case .sessions: "timer"
        case .core: "figure.strengthtraining.functional"
        case .breathing: "wind"
        }
    }

    /// Free accounts get the guide, the checks and the first session of the day.
    var isPremium: Bool {
        self == .core || self == .breathing
    }

    /// Steps that only need doing once; after that they stay ticked.
    var isOneTime: Bool {
        self == .guide || self == .muscleTest || self == .quiz
    }
}
