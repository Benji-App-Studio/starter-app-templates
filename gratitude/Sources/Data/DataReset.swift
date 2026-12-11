import Foundation
import SwiftData

/// Deletes everything the person made: entries, photos, folders, recordings, bookmarks, boards and challenge runs.
/// The subscription and onboarding answers stay.
enum DataReset {
    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: EntryPhoto.self)
        try? context.delete(model: JournalEntry.self)
        try? context.delete(model: FolderAffirmation.self)
        try? context.delete(model: AffirmationFolder.self)
        try? context.delete(model: ZenBookmark.self)
        try? context.delete(model: VisionPhoto.self)
        try? context.delete(model: VisionSection.self)
        try? context.delete(model: VisionBoard.self)
        try? context.delete(model: ChallengeRun.self)
        try? context.save()
        VoiceStore.deleteAll()
    }
}
