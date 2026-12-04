import Foundation

/// The picker's and library's three orders: by name, by rank (best first), or only the exercises
/// already logged, most recent first.
enum ExerciseSort: String, CaseIterable, Identifiable {
    case alphabetical, rank, performed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .alphabetical: "Alphabetical"
        case .rank: "By rank"
        case .performed: "Performed"
        }
    }

    func order(_ items: [ExerciseInfo], ranks: [String: ExerciseRank], lastDone: [String: Date]) -> [ExerciseInfo] {
        let byName = items.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        switch self {
        case .alphabetical:
            return byName
        case .rank:
            let ranked = byName.filter { ranks[$0.id] != nil }.sorted { lhs, rhs in
                let left = ranks[lhs.id]
                let right = ranks[rhs.id]
                let leftScore = Double(left?.tier.rawValue ?? 0) + (left?.progress ?? 0)
                let rightScore = Double(right?.tier.rawValue ?? 0) + (right?.progress ?? 0)
                return leftScore == rightScore
                    ? lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
                    : leftScore > rightScore
            }
            return ranked + byName.filter { ranks[$0.id] == nil }
        case .performed:
            return byName.filter { lastDone[$0.id] != nil }.sorted {
                (lastDone[$0.id] ?? .distantPast) > (lastDone[$1.id] ?? .distantPast)
            }
        }
    }

    /// The start of the latest finished workout with a checked set of each exercise.
    static func lastPerformed(in workouts: [Workout]) -> [String: Date] {
        var dates: [String: Date] = [:]
        for workout in workouts where workout.finishedAt != nil {
            for set in workout.sets where set.completed {
                dates[set.exerciseID] = max(dates[set.exerciseID] ?? workout.startedAt, workout.startedAt)
            }
        }
        return dates
    }
}
