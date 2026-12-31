import SwiftData

/// Settings › Delete my data. Removes what Grainbox stored: prints, collages, originals, mixes,
/// loved films and the trial reminder. Copies already saved to Photos are not touched.
enum DataEraser {
    static func eraseAll(in context: ModelContext, model: AppModel) throws {
        try context.delete(model: RollItem.self)
        try context.delete(model: Mix.self)
        try context.save()
        RollFiles.deleteAll()
        TrialReminder.cancel()
        model.wantsTrialReminder = false
        model.favoriteFilms = []
    }
}
