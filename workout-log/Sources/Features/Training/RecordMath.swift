import Foundation
import SwiftData

/// Personal records and per-exercise history, computed from finished workouts.
enum RecordMath {
    /// Heaviest checked weight per exercise across finished workouts other than `excluding`.
    static func bestWeights(in workouts: [Workout], excluding: Workout? = nil) -> [String: Double] {
        var best: [String: Double] = [:]
        for workout in workouts where workout.finishedAt != nil && workout != excluding {
            for set in workout.sets where set.completed {
                guard let weight = set.weightKg else { continue }
                best[set.exerciseID] = max(best[set.exerciseID] ?? weight, weight)
            }
        }
        return best
    }

    /// The personal-record rule, shared by the live set table and the saved workout: the heaviest
    /// checked set of an exercise in this workout is a record when it beats that exercise's best
    /// from earlier finished workouts. With no earlier best there is nothing to beat, so the first
    /// time an exercise is logged only sets the baseline. One lift beaten is one record: when two
    /// sets reach the same top weight, only the first one (in table order) is the record.
    /// Returns the ids of the record sets.
    static func personalRecords(_ sets: [RecordCandidate], previousBest: [String: Double]) -> Set<PersistentIdentifier> {
        let counted = sets
            .filter { $0.completed && $0.weightKg != nil && ($0.reps ?? 0) > 0 }
            .sorted { $0.order < $1.order }
        var top: [String: Double] = [:]
        for set in counted {
            top[set.exerciseID] = max(top[set.exerciseID] ?? 0, set.weightKg ?? 0)
        }
        var records = Set<PersistentIdentifier>()
        var recorded = Set<String>()
        for set in counted where !recorded.contains(set.exerciseID) {
            guard let best = previousBest[set.exerciseID], let weight = set.weightKg else { continue }
            if weight == top[set.exerciseID], weight > best {
                records.insert(set.id)
                recorded.insert(set.exerciseID)
            }
        }
        return records
    }

    /// Saves the record flags on a workout's sets. Returns how many are records.
    @discardableResult
    static func markRecords(on workout: Workout, all workouts: [Workout]) -> Int {
        let best = bestWeights(in: workouts, excluding: workout)
        let records = personalRecords(workout.sets.map(RecordCandidate.init), previousBest: best)
        for set in workout.sets {
            set.isPR = records.contains(set.persistentModelID)
        }
        return records.count
    }

    /// Works the record flags out again for every finished workout, oldest first, each against the
    /// workouts before it. Run after a workout is deleted or a saved set changes: the workout after it may no longer have
    /// beaten anything, or may now be the first time a lift was logged.
    static func remarkRecords(in workouts: [Workout]) {
        var best: [String: Double] = [:]
        for workout in workouts.filter({ $0.finishedAt != nil }).sorted(by: { $0.startedAt < $1.startedAt }) {
            let records = personalRecords(workout.sets.map(RecordCandidate.init), previousBest: best)
            for set in workout.sets {
                let isRecord = records.contains(set.persistentModelID)
                if set.isPR != isRecord { set.isPR = isRecord }
                if set.completed, let weight = set.weightKg {
                    best[set.exerciseID] = max(best[set.exerciseID] ?? weight, weight)
                }
            }
        }
    }

    /// The checked sets of this exercise from its most recent finished workout, for "Last time".
    static func previousSets(of exerciseID: String, in workouts: [Workout], excluding: Workout?) -> [SetValues] {
        let latest = workouts
            .filter { $0.finishedAt != nil && $0 != excluding && $0.sets.contains { $0.exerciseID == exerciseID && $0.completed } }
            .max { $0.startedAt < $1.startedAt }
        guard let latest else { return [] }
        return latest.orderedSets
            .filter { $0.exerciseID == exerciseID && $0.completed }
            .map { SetValues(weightKg: $0.weightKg, reps: $0.reps) }
    }

    /// Epley estimate of a one-rep max.
    static func oneRepMax(weightKg: Double, reps: Int) -> Double {
        reps <= 1 ? weightKg : weightKg * (1 + Double(reps) / 30)
    }

    /// One record per exercise with at least one checked weighted set, newest record first.
    static func records(in workouts: [Workout]) -> [ExerciseRecord] {
        var best: [String: (set: WorkoutSet, date: Date)] = [:]
        var oneRepMax: [String: Double] = [:]
        var sessions: [String: Set<PersistentIdentifier>] = [:]
        for workout in workouts where workout.finishedAt != nil {
            for set in workout.sets where set.completed {
                sessions[set.exerciseID, default: []].insert(workout.persistentModelID)
                guard let weight = set.weightKg, let reps = set.reps else { continue }
                oneRepMax[set.exerciseID] = max(oneRepMax[set.exerciseID] ?? 0, weight * (1 + Double(reps) / 30))
                guard reps > 0 else { continue }
                if let current = best[set.exerciseID] {
                    let currentWeight = current.set.weightKg ?? 0
                    let currentReps = current.set.reps ?? 0
                    // Heavier, or the same weight for more reps. A lift that is only matched keeps
                    // the date it was first done, wherever the workouts come in the list.
                    let better = weight > currentWeight
                        || (weight == currentWeight && reps > currentReps)
                        || (weight == currentWeight && reps == currentReps && workout.startedAt < current.date)
                    if better { best[set.exerciseID] = (set, workout.startedAt) }
                } else {
                    best[set.exerciseID] = (set, workout.startedAt)
                }
            }
        }
        return best.map { id, entry in
            ExerciseRecord(
                exerciseID: id,
                bestWeightKg: entry.set.weightKg ?? 0,
                bestReps: entry.set.reps ?? 0,
                achievedAt: entry.date,
                oneRepMaxKg: oneRepMax[id] ?? 0,
                sessions: sessions[id]?.count ?? 0
            )
        }
        // Two records from the same workout have the same date; the id keeps their order the same
        // on every visit.
        .sorted { ($0.achievedAt, $1.exerciseID) > ($1.achievedAt, $0.exerciseID) }
    }

    /// Every finished session of one exercise, newest first, with its checked sets.
    static func sessions(of exerciseID: String, in workouts: [Workout]) -> [ExerciseSession] {
        workouts
            .filter { $0.finishedAt != nil }
            .sorted { $0.startedAt > $1.startedAt }
            .compactMap { workout in
                let sets = workout.orderedSets.filter { $0.exerciseID == exerciseID && $0.completed }
                guard !sets.isEmpty else { return nil }
                return ExerciseSession(
                    workoutID: workout.persistentModelID,
                    workoutName: workout.name,
                    startedAt: workout.startedAt,
                    sets: sets.map { LoggedSet(setNumber: $0.setNumber, weightKg: $0.weightKg, reps: $0.reps, isPR: $0.isPR) }
                )
            }
    }

    /// Each exercise's top checked weight per finished workout, oldest first, the last `limit`
    /// sessions only: the record rows' trend. Sets without a weight are left out.
    static func topSetTrends(in workouts: [Workout], limit: Int) -> [String: [Double]] {
        var trends: [String: [Double]] = [:]
        for workout in workouts.filter({ $0.finishedAt != nil }).sorted(by: { $0.startedAt < $1.startedAt }) {
            var top: [String: Double] = [:]
            for set in workout.sets where set.completed {
                guard let weight = set.weightKg else { continue }
                top[set.exerciseID] = max(top[set.exerciseID] ?? weight, weight)
            }
            for (id, weight) in top {
                trends[id, default: []].append(weight)
            }
        }
        return trends.mapValues { Array($0.suffix(limit)) }
    }
}
