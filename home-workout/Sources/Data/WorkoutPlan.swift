import Foundation

/// A four-week program built from the goal. It rotates through a few workouts, one per workout day.
struct WorkoutPlan: Identifiable, Hashable {
    let goal: Goal
    let title: String
    let summary: String
    let rotation: [Workout]
    let weeks = 4

    var id: String { goal.rawValue }

    static func forGoal(_ goal: Goal) -> WorkoutPlan {
        switch goal {
        case .loseWeight:
            WorkoutPlan(goal: goal, title: "Burn Plan", summary: "Cardio-heavy circuits that keep you moving",
                        rotation: [.cardio, .classic, .lower, .core])
        case .getStrong:
            WorkoutPlan(goal: goal, title: "Strength Plan", summary: "Upper, lower and core days in turn",
                        rotation: [.upper, .lower, .core, .classic])
        case .getFit:
            WorkoutPlan(goal: goal, title: "Everyday Fit", summary: "A balanced mix, gentle on day one",
                        rotation: [.classic, .quiet, .core, .cardio])
        }
    }

    static let all: [WorkoutPlan] = Goal.allCases.map { forGoal($0) }

    func totalSessions(daysPerWeek: Int) -> Int {
        weeks * max(1, daysPerWeek)
    }

    /// The workout for session number `done` (zero based).
    func workout(after done: Int) -> Workout {
        rotation[done % rotation.count]
    }
}
