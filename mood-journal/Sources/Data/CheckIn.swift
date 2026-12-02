import Foundation
import SwiftData

/// One day's check-in. There is at most one per calendar day (enforced by `ModelContext.saveCheckIn`).
@Model
final class CheckIn {
    /// Local calendar day, `yyyy-MM-dd`, so a check-in never shifts with time zones.
    var day: String
    /// 1 (awful) to 5 (great).
    var score: Int
    var note: String
    /// `NoteKind` raw value.
    var noteKindRaw: String
    var createdAt: Date
    var updatedAt: Date
    @Relationship(deleteRule: .cascade, inverse: \CheckInTag.checkIn)
    var tagRows: [CheckInTag] = []

    @MainActor
    init(day: String, score: Int, note: String, noteKind: NoteKind, createdAt: Date = .now) {
        self.day = day
        self.score = score
        self.note = note
        self.noteKindRaw = noteKind.rawValue
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }

    @MainActor var mood: Mood { Mood(score: score) }
    @MainActor var noteKind: NoteKind { NoteKind(rawValue: noteKindRaw) ?? .free }
    /// Tag labels in a stable order.
    @MainActor var tags: [String] { tagRows.map(\.label).sorted() }
}
