import Foundation

/// How rested each muscle group is: 0 just trained, 1 fully recovered after `recoveryHours`.
enum RecoveryMath {
    static let recoveryHours = 72.0

    static func freshness(in workouts: [Workout], index: ExerciseIndex, now: Date = .now) -> [MuscleGroup: Double] {
        var last: [MuscleGroup: Date] = [:]
        for workout in workouts where workout.finishedAt != nil {
            for set in workout.completedSets {
                let muscle = index.info(set.exerciseID).muscle
                last[muscle] = max(last[muscle] ?? .distantPast, workout.startedAt)
            }
        }
        var result: [MuscleGroup: Double] = [:]
        for muscle in MuscleGroup.allCases {
            guard let date = last[muscle] else { result[muscle] = 1; continue }
            result[muscle] = min(max(now.timeIntervalSince(date) / 3_600 / recoveryHours, 0), 1)
        }
        return result
    }

    /// Muscles at or above 0.9: ready to train.
    static func ready(_ freshness: [MuscleGroup: Double]) -> [MuscleGroup] {
        MuscleGroup.allCases.filter { (freshness[$0] ?? 1) >= 0.9 }
    }
}
