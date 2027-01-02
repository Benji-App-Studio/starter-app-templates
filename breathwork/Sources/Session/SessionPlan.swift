import Foundation

/// What the player plays: one exercise, or a routine of several, for a set time.
struct SessionPlan: Identifiable, Hashable, Sendable {
    let id = UUID()
    /// The exercise or routine id, stored with the finished session.
    let sourceID: String
    let title: String
    let category: Category
    let summary: String
    let segments: [SessionSegment]
    /// Sets have fixed parts; for a single breath you pick the length.
    let isRoutine: Bool

    var seconds: Double { segments.reduce(0) { $0 + $1.seconds } }
    var minutes: Int { max(1, Int((seconds / 60).rounded())) }

    static func exercise(_ exercise: Exercise, minutes: Int) -> SessionPlan {
        SessionPlan(sourceID: exercise.id, title: exercise.name, category: exercise.category,
                    summary: exercise.summary, segments: [SessionSegment(exercise: exercise, minutes: minutes)],
                    isRoutine: false)
    }

    /// A few breaths to try one out in the first run.
    static func tryOut(_ exercise: Exercise) -> SessionPlan {
        SessionPlan(sourceID: exercise.id, title: exercise.name, category: exercise.category, summary: exercise.summary,
                    segments: [SessionSegment(exercise: exercise, cycles: exercise.cycle > 10 ? 1 : 2)], isRoutine: false)
    }

    static func routine(_ routine: Routine) -> SessionPlan {
        let segments = routine.parts.compactMap { part in
            Catalog.exercise(part.exerciseID).map { SessionSegment(exercise: $0, minutes: part.minutes) }
        }
        return SessionPlan(sourceID: routine.id, title: routine.name, category: routine.category,
                           summary: routine.blurb, segments: segments, isRoutine: true)
    }

    /// How many breaths it has in all.
    var breaths: Int { segments.reduce(0) { $0 + $1.cycles } }
}
