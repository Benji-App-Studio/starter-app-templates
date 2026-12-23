import SwiftData

/// Deletes every SwiftData record the app keeps.
enum DataReset {
    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: SessionRecord.self)
        try? context.delete(model: StepCompletion.self)
        try? context.save()
    }
}
