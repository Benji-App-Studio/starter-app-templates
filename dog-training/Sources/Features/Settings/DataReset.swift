import SwiftData

/// Deletes every SwiftData record the app keeps.
enum DataReset {
    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: LessonRecord.self)
        try? context.delete(model: ChecklistTick.self)
        try? context.delete(model: MasteredCommand.self)
        try? context.delete(model: TrainingSession.self)
        try? context.delete(model: Walk.self)
        try? context.delete(model: CareEvent.self)
        try? context.delete(model: HealthCheck.self)
        try? context.delete(model: Moment.self)
        try? context.save()
    }
}
