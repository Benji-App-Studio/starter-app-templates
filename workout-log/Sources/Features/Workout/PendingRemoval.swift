import Foundation

/// A removal from the live table that would delete checked sets, waiting on a confirmation.
struct PendingRemoval: Identifiable {
    enum Kind {
        case exercise, lastSet
    }

    let id = UUID()
    let kind: Kind
    let group: ExerciseGroup
    let exerciseName: String

    var title: String {
        switch kind {
        case .exercise: "Remove \(exerciseName)?"
        case .lastSet: "Remove set \(group.sets.count)?"
        }
    }

    var message: String {
        switch kind {
        case .exercise:
            let checked = group.sets.count(where: \.completed)
            return "Its \(Formats.count(checked, "checked set")) will be deleted from this workout."
        case .lastSet:
            return "It is checked off. Removing it deletes it from this workout."
        }
    }

    var confirmTitle: String {
        switch kind {
        case .exercise: "Remove exercise"
        case .lastSet: "Remove set"
        }
    }
}
