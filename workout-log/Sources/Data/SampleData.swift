import Foundation
import SwiftData

/// Development only: five weeks of finished workouts over the routines (Monday, Wednesday and Friday
/// at 18:00), weights creeping up 2.5 kg a week, so History, the charts and Records have something
/// to show.
enum SampleData {
    private static let weeks = 5
    private static let trainingDays = [0, 2, 4]
    private static let bodyweight: Set<String> = ["pull-up", "push-up", "dip", "plank", "hanging-knee-raise", "ab-wheel", "russian-twist"]
    private static let baseWeights: [String: Double] = [
        "squat": 80, "front-squat": 60, "deadlift": 100, "romanian-deadlift": 70, "bench-press": 60,
        "incline-bench-press": 50, "incline-dumbbell-press": 22.5, "dumbbell-press": 25, "overhead-press": 40,
        "dumbbell-shoulder-press": 17.5, "barbell-row": 60, "lat-pulldown": 55, "seated-cable-row": 55,
        "leg-press": 140, "hip-thrust": 90, "leg-curl": 40, "calf-raise": 80, "bulgarian-split-squat": 16,
    ]

    static func load(model: AppModel, in context: ModelContext) {
        StarterSeeder.seedIfNeeded(model: model, in: context)
        let routines = ((try? context.fetch(FetchDescriptor<Routine>())) ?? []).sorted { $0.order < $1.order }
        guard !routines.isEmpty else { return }
        let monday = DateMath.startOfWeek(.now)
        var history = (try? context.fetch(FetchDescriptor<Workout>())) ?? []
        var routineIndex = 0

        for week in stride(from: weeks - 1, through: 0, by: -1) {
            for day in trainingDays {
                let date = DateMath.adding(days: day - week * 7, to: monday)
                let start = DateMath.calendar.date(bySettingHour: 18, minute: 0, second: 0, of: date) ?? date
                guard start <= .now else { continue }
                let routine = routines[routineIndex % routines.count]
                routineIndex += 1
                let progress = weeks - 1 - week
                let workout = Workout(name: routine.name, startedAt: start)
                context.insert(workout)
                workout.routine = routine
                for entry in routine.orderedEntries {
                    let weightless = bodyweight.contains(entry.exerciseID)
                    let weight: Double? = weightless ? nil : (baseWeights[entry.exerciseID] ?? 20) + Double(progress) * 2.5
                    for number in 1...max(1, entry.targetSets) {
                        let reps = weightless ? 10 + progress : (number == entry.targetSets ? 6 : 8)
                        let set = WorkoutActions.addSet(
                            to: workout, exerciseID: entry.exerciseID, position: entry.position, number: number,
                            values: SetValues(weightKg: weight, reps: reps), in: context
                        )
                        set.completed = true
                    }
                }
                RecordMath.markRecords(on: workout, all: history)
                workout.finishedAt = start.addingTimeInterval(Double(52 + (progress % 3) * 4) * 60)
                history.append(workout)
            }
        }
        try? context.save()
    }
}
