import Foundation

/// A removed day in plain values, kept just long enough to offer Undo.
struct CheckInSnapshot: Identifiable, Equatable {
    let day: String
    let mood: Mood
    let note: String
    let noteKind: NoteKind
    let tags: [String]
    let createdAt: Date
    let updatedAt: Date

    var id: String { day }

    init(_ checkIn: CheckIn) {
        day = checkIn.day
        mood = checkIn.mood
        note = checkIn.note
        noteKind = checkIn.noteKind
        tags = checkIn.tags
        createdAt = checkIn.createdAt
        updatedAt = checkIn.updatedAt
    }
}
