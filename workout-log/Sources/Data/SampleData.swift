import Foundation
import SwiftData

/// Development only: a believable profile when onboarding left it empty, five weeks of finished
/// workouts over the routines (Monday, Wednesday and Friday at 18:00) with weights creeping up 2.5 kg a
/// week, two weeks of meals and a run of weigh-ins, so every tab has something to show. Meals and
/// weigh-ins are skipped if they already exist, so loading twice doesn't double them.
enum SampleData {
    private static let weeks = 5
    private static let trainingDays = [0, 2, 4]
    private static let baseWeights: [String: Double] = [
        "squat": 80, "front-squat": 60, "deadlift": 100, "romanian-deadlift": 70, "bench-press": 60,
        "incline-bench-press": 50, "incline-dumbbell-press": 22.5, "dumbbell-press": 25, "overhead-press": 40,
        "dumbbell-shoulder-press": 17.5, "barbell-row": 60, "lat-pulldown": 55, "seated-cable-row": 55,
        "leg-press": 140, "hip-thrust": 90, "leg-curl": 40, "calf-raise": 80, "bulgarian-split-squat": 16,
    ]

    /// Breakfast, lunch, dinner and a snack: name, kcal, protein, carbs, fat, hour.
    private static let menu: [(slot: MealSlot, name: String, kcal: Int, p: Double, c: Double, f: Double, hour: Int)] = [
        (.breakfast, "Oats with berries", 420, 18, 62, 10, 8),
        (.breakfast, "Eggs on toast", 480, 26, 38, 22, 8),
        (.breakfast, "Greek yogurt bowl", 360, 28, 40, 9, 7),
        (.lunch, "Chicken rice bowl", 650, 45, 72, 16, 13),
        (.lunch, "Tuna wrap", 540, 38, 50, 18, 12),
        (.lunch, "Lentil soup and bread", 520, 24, 78, 11, 13),
        (.dinner, "Salmon, potatoes and greens", 720, 44, 58, 30, 19),
        (.dinner, "Beef stir-fry", 680, 42, 66, 24, 19),
        (.dinner, "Pasta with turkey ragu", 760, 46, 92, 18, 20),
        (.snack, "Protein shake", 220, 30, 12, 4, 16),
        (.snack, "Banana and peanut butter", 290, 8, 34, 14, 16),
        (.snack, "Cottage cheese", 180, 22, 8, 5, 21),
    ]

    static func load(model: AppModel, in context: ModelContext) {
        StarterSeeder.seedIfNeeded(model: model, in: context)
        fillProfile(model)
        addMeals(in: context)
        addWeighIns(model: model, in: context)
        addWorkouts(in: context)
        try? context.save()
    }

    private static func fillProfile(_ model: AppModel) {
        let defaults: [(String, String)] = [
            (ProfileKey.name, "Sam"), (ProfileKey.goal, FitnessGoal.buildMuscle.rawValue), (ProfileKey.sex, Sex.male.rawValue),
            (ProfileKey.age, "29"), (ProfileKey.heightCm, "178"), (ProfileKey.weightKg, "80.4"), (ProfileKey.targetKg, "77"),
            (ProfileKey.avatar, "2"),
        ]
        for (key, value) in defaults where model.answer(key) == nil {
            model.setAnswer(value, for: key)
        }
    }

    private static func addMeals(in context: ModelContext) {
        guard ((try? context.fetchCount(FetchDescriptor<Meal>())) ?? 0) == 0 else { return }
        let today = DateMath.startOfDay(.now)
        for back in 0..<14 {
            let day = DateMath.adding(days: -back, to: today)
            for slot in MealSlot.allCases {
                let options = menu.filter { $0.slot == slot }
                // Skip a few snacks so days differ, and only log today's meals up to now.
                if slot == .snack && back % 3 == 1 { continue }
                let item = options[back % options.count]
                let date = DateMath.calendar.date(bySettingHour: item.hour, minute: 15, second: 0, of: day) ?? day
                guard date <= .now else { continue }
                context.insert(Meal(date: date, slot: slot, name: item.name, kcal: item.kcal,
                                    proteinG: item.p, carbsG: item.c, fatG: item.f))
            }
        }
    }

    /// Weigh-ins over four weeks that lead to the profile weight, coming from the side away from the target.
    private static func addWeighIns(model: AppModel, in context: ModelContext) {
        // Onboarding logs today's weight, so one entry is still an empty history.
        guard ((try? context.fetchCount(FetchDescriptor<BodyWeightEntry>())) ?? 0) < 2 else { return }
        let latest = model.profile.weightKg
        let steps = [1.6, 1.3, 1.1, 1.2, 0.8, 0.5, 0.3, 0]
        let side: Double = model.profile.targetKg > latest ? -1 : 1
        let today = DateMath.startOfDay(.now)
        for (offset, extra) in steps.dropLast().enumerated() {
            let day = DateMath.adding(days: -(steps.count - 1 - offset) * 4, to: today)
            let date = DateMath.calendar.date(bySettingHour: 7, minute: 30, second: 0, of: day) ?? day
            context.insert(BodyWeightEntry(date: min(date, .now), kg: ((latest + side * extra) * 10).rounded() / 10))
        }
    }

    private static func addWorkouts(in context: ModelContext) {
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
                    let weightless = ExerciseLibrary.byID[entry.exerciseID]?.isBodyweight ?? false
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
    }
}
