import SwiftData

/// Deletes every SwiftData record the app keeps. The lists are seeded again on next use.
enum DataReset {
    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: Attack.self)
        try? context.delete(model: DiaryItem.self)
        try? context.save()
    }
}
