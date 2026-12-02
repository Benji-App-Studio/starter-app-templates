import Foundation

/// Set blocks for a row: a routine's planned sets, or a finished session's checked sets.
enum BlockGroups {
    /// One group per exercise with a planned block per target set.
    static func planned(_ routine: Routine) -> [[SetBlock]] {
        routine.orderedEntries.map { Array(repeating: .planned, count: max(1, $0.targetSets)) }
    }

    /// One group per exercise with a block per checked set: amber this week, steel before it, red
    /// for a record.
    static func session(_ workout: Workout, now: Date = .now) -> [[SetBlock]] {
        let isThisWeek = workout.startedAt >= DateMath.startOfWeek(now)
        var groups: [[SetBlock]] = []
        var position: Int?
        for set in workout.completedSets {
            let block: SetBlock = set.isPR ? .record : isThisWeek ? .done : .past
            if set.exercisePosition == position, !groups.isEmpty {
                groups[groups.count - 1].append(block)
            } else {
                groups.append([block])
                position = set.exercisePosition
            }
        }
        return groups
    }
}
