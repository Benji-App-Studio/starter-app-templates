import Foundation

/// A set of moves played in one go: a day of the programme, a course lesson or an activity.
struct Workout: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let about: String
    let benefits: [String]
    let exerciseIDs: [String]
    var tint: Tint = .peach
    var isPro = false

    var exercises: [Exercise] { ExerciseLibrary.exercises(exerciseIDs) }
    var seconds: Int { exercises.reduce(0) { $0 + $1.duration } }
    /// At least one, rounded to the nearest minute.
    var minutes: Int { max(1, Int((Double(seconds) / 60).rounded())) }
    var art: String { exercises.first?.art ?? Art.miraFront }

    /// The areas the moves cover, in face order.
    var areas: [FaceArea] {
        let covered = Set(exercises.flatMap(\.areas))
        return FaceArea.allCases.filter(covered.contains)
    }
}
