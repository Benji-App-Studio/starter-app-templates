import Foundation

/// A check-in being written but not saved yet: the mood (nil until the face is moved), the tags,
/// the note type and the words.
struct CheckInDraft: Codable, Equatable {
    var score: Int?
    var tags: [String]
    var noteKindRaw: String
    var note: String
}
