import SwiftData

/// Deletes every SwiftData record the app keeps: finished lessons and chord game scores.
enum DataReset {
    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: LessonCompletion.self)
        try? context.delete(model: GameResult.self)
        try? context.save()
    }
}
