import Foundation
import SwiftData

/// Reads and writes check-ins. A day never has two: saving fetches the day first and updates it.
extension ModelContext {
    func checkIn(on day: String) -> CheckIn? {
        var descriptor = FetchDescriptor<CheckIn>(predicate: #Predicate { $0.day == day })
        descriptor.fetchLimit = 1
        return (try? fetch(descriptor))?.first
    }

    /// Saves the day, or throws (and leaves the store as it was) when the write fails, so the screen
    /// can say so and keep the person's words.
    @discardableResult
    func saveCheckIn(
        day: String,
        mood: Mood,
        note: String,
        noteKind: NoteKind,
        tags: [String],
        createdAt: Date = .now
    ) throws -> CheckIn {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let entry: CheckIn
        if let existing = checkIn(on: day) {
            entry = existing
            entry.score = mood.rawValue
            entry.note = trimmed
            entry.noteKindRaw = noteKind.rawValue
            entry.updatedAt = .now
            for row in entry.tagRows { delete(row) }
            entry.tagRows = []
        } else {
            entry = CheckIn(day: day, score: mood.rawValue, note: trimmed, noteKind: noteKind, createdAt: createdAt)
            insert(entry)
        }
        entry.tagRows = Set(tags).sorted().map { CheckInTag(label: $0) }
        do {
            try save()
        } catch {
            rollback()
            throw error
        }
        return entry
    }

    /// Removes a day and hands back what it held, so the Journal can offer Undo.
    func removeCheckIn(_ checkIn: CheckIn) -> CheckInSnapshot {
        let snapshot = CheckInSnapshot(checkIn)
        delete(checkIn)
        try? save()
        DraftStore.clear(snapshot.day)
        return snapshot
    }

    /// Puts a removed day back as it was, including when it was first written.
    func restore(_ snapshot: CheckInSnapshot) throws {
        let entry = try saveCheckIn(
            day: snapshot.day,
            mood: snapshot.mood,
            note: snapshot.note,
            noteKind: snapshot.noteKind,
            tags: snapshot.tags,
            createdAt: snapshot.createdAt
        )
        entry.updatedAt = snapshot.updatedAt
        try? save()
    }

    /// Deletes row by row (not a batch delete) so every `@Query` list updates at once.
    func deleteAllCheckIns() {
        for checkIn in (try? fetch(FetchDescriptor<CheckIn>())) ?? [] {
            delete(checkIn)
        }
        try? save()
    }
}
