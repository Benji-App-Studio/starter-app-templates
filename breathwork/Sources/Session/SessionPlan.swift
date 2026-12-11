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
    /// Routines have fixed parts; single exercises let you pick the length.
    let isRoutine: Bool

    var seconds: Double { segments.reduce(0) { $0 + $1.seconds } }
    var minutes: Int { max(1, Int((seconds / 60).rounded())) }

    static func exercise(_ exercise: Exercise, minutes: Int) -> SessionPlan {
        SessionPlan(sourceID: exercise.id, title: exercise.name, category: exercise.category,
                    summary: exercise.summary, segments: [SessionSegment(exercise: exercise, minutes: minutes)],
                    isRoutine: false)
    }

    static func routine(_ routine: Routine) -> SessionPlan {
        let segments = routine.parts.compactMap { part in
            Catalog.exercise(part.exerciseID).map { SessionSegment(exercise: $0, minutes: part.minutes) }
        }
        return SessionPlan(sourceID: routine.id, title: routine.name, category: routine.category,
                           summary: routine.blurb, segments: segments, isRoutine: true)
    }

    /// The same plan at another length (single exercises only).
    func with(minutes: Int) -> SessionPlan {
        guard !isRoutine, let exercise = segments.first?.exercise else { return self }
        return .exercise(exercise, minutes: minutes)
    }
}
