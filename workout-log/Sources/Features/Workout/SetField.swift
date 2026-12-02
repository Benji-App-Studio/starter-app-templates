import SwiftData

/// One number field of the live set table. The workout screen owns a single focus of this type, so
/// the keyboard's Next can walk weight → reps → the next set's weight.
struct SetField: Hashable {
    enum Kind: Hashable {
        case weight, reps
    }

    let set: PersistentIdentifier
    /// The exercise's position in the workout: its table is one lazy child, scrolled to as a whole.
    let group: Int
    let kind: Kind

    init(_ set: WorkoutSet, _ kind: Kind) {
        self.set = set.persistentModelID
        group = set.exercisePosition
        self.kind = kind
    }

    /// The scroll id of an exercise's table in the live workout.
    static func tableID(_ group: Int) -> String {
        "exercise-\(group)"
    }

    /// Every field in table order: each set's weight, then its reps.
    static func order(_ groups: [ExerciseGroup]) -> [SetField] {
        groups.flatMap(\.sets).flatMap { [SetField($0, .weight), SetField($0, .reps)] }
    }
}
