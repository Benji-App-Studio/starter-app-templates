import Foundation
import SwiftData

/// Reads and writes check-ins. A day never has two: saving fetches the day first and updates it.
extension ModelContext {
    func checkIn(on day: String) -> CheckIn? {
        var descriptor = FetchDescriptor<CheckIn>(predicate: #Predicate { $0.day == day })
        descriptor.fetchLimit = 1
        return (try? fetch(descriptor))?.first
    }

    @discardableResult
    func saveCheckIn(day: String, mood: Mood, note: String, noteKind: NoteKind, tags: [String]) -> CheckIn {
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
            entry = CheckIn(day: day, score: mood.rawValue, note: trimmed, noteKind: noteKind)
            insert(entry)
        }
        entry.tagRows = Set(tags).sorted().map { CheckInTag(label: $0) }
        try? save()
        return entry
    }

    func deleteCheckIn(_ checkIn: CheckIn) {
        delete(checkIn)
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
