import Foundation
import SwiftData

/// Every write to workouts and sets, so the live table, Home and History agree on the rules.
enum WorkoutActions {
    /// The one unfinished workout, if any.
    static func active(in context: ModelContext) -> Workout? {
        var descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate { $0.finishedAt == nil },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    /// Creates a workout with one empty row per target set of the routine (none for an empty workout).
    @discardableResult
    static func start(_ routine: Routine?, in context: ModelContext) -> Workout {
        let workout = Workout(name: routine?.name ?? "Workout")
        context.insert(workout)
        workout.routine = routine
        for entry in routine?.orderedEntries ?? [] {
            for number in 1...max(1, entry.targetSets) {
                addSet(to: workout, exerciseID: entry.exerciseID, position: entry.position, number: number, in: context)
            }
        }
        try? context.save()
        return workout
    }

    @discardableResult
    static func addSet(to workout: Workout, exerciseID: String, position: Int, number: Int, values: SetValues = SetValues(), in context: ModelContext) -> WorkoutSet {
        let set = WorkoutSet(exerciseID: exerciseID, exercisePosition: position, setNumber: number, weightKg: values.weightKg, reps: values.reps)
        context.insert(set)
        set.workout = workout
        return set
    }

    /// Adds picked exercises to the end of the table, each with as many rows as last time (at least three).
    static func addExercises(_ ids: [String], to workout: Workout, history: [Workout], in context: ModelContext) {
        var position = (workout.sets.map(\.exercisePosition).max() ?? -1) + 1
        for id in ids {
            let previous = RecordMath.previousSets(of: id, in: history, excluding: workout)
            let count = max(TrainingOptions.defaultSets, previous.count)
            for number in 1...count {
                addSet(to: workout, exerciseID: id, position: position, number: number, in: context)
            }
            position += 1
        }
        try? context.save()
    }

    static func removeSet(_ set: WorkoutSet, in context: ModelContext) {
        set.workout?.sets.removeAll { $0 == set }
        context.delete(set)
        try? context.save()
    }

    static func removeExercise(at position: Int, from workout: Workout, in context: ModelContext) {
        let doomed = workout.sets.filter { $0.exercisePosition == position }
        workout.sets.removeAll { $0.exercisePosition == position }
        for set in doomed { context.delete(set) }
        try? context.save()
    }

    /// Drops the rows never checked off, flags the records and closes the workout. Returns false when
    /// the store could not write it; the workout then stays open so nothing checked is lost.
    @discardableResult
    static func finish(_ workout: Workout, history: [Workout], in context: ModelContext) -> Bool {
        let unchecked = workout.sets.filter { !$0.completed }
        workout.sets.removeAll { !$0.completed }
        for set in unchecked { context.delete(set) }
        RecordMath.markRecords(on: workout, all: history)
        workout.finishedAt = .now
        do {
            try context.save()
            return true
        } catch {
            workout.finishedAt = nil
            return false
        }
    }

    /// Puts a saved set right and works the records out again.
    static func update(_ set: WorkoutSet, weightKg: Double?, reps: Int, in context: ModelContext) {
        set.weightKg = weightKg
        set.reps = reps
        remarkAll(in: context)
    }

    /// Takes one set out of a finished workout, numbers the ones after it again and works the records out.
    static func removeSavedSet(_ set: WorkoutSet, in context: ModelContext) {
        let siblings = set.workout?.sets.filter { $0.exercisePosition == set.exercisePosition && $0 != set } ?? []
        removeSet(set, in: context)
        for (offset, sibling) in siblings.sorted(by: { $0.setNumber < $1.setNumber }).enumerated() {
            sibling.setNumber = offset + 1
        }
        remarkAll(in: context)
    }

    /// Deletes the workout, then works the record flags out again: a later workout may have been a
    /// record only against the one that is gone.
    static func delete(_ workout: Workout, in context: ModelContext) {
        context.delete(workout)
        remarkAll(in: context)
    }

    private static func remarkAll(in context: ModelContext) {
        try? context.save()
        let rest = (try? context.fetch(FetchDescriptor<Workout>())) ?? []
        RecordMath.remarkRecords(in: rest.filter { !$0.isDeleted })
        try? context.save()
    }

    /// Every workout and set. Routines and exercises stay. One by one rather than a batch delete, so
    /// @Query screens update and sets cascade.
    static func deleteAll(in context: ModelContext) {
        let workouts = (try? context.fetch(FetchDescriptor<Workout>())) ?? []
        workouts.forEach(context.delete)
        try? context.save()
    }

    /// Everything the user created: workouts, routines and custom exercises. Used by Reset app.
    static func deleteEverything(in context: ModelContext) {
        deleteAll(in: context)
        let routines = (try? context.fetch(FetchDescriptor<Routine>())) ?? []
        routines.forEach(context.delete)
        let custom = (try? context.fetch(FetchDescriptor<CustomExercise>())) ?? []
        custom.forEach(context.delete)
        try? context.save()
    }
}
