import SwiftData

/// Removes every row Stridely stores. Used by Delete all data and before loading samples.
enum DataWipe {
    static func all(in context: ModelContext) {
        try? context.delete(model: DayActivity.self)
        try? context.delete(model: WorkoutRecord.self)
        try? context.delete(model: WeightEntry.self)
        try? context.delete(model: ChallengeRun.self)
        try? context.save()
    }
}
