import Foundation

/// The starting point for a new journal entry. A challenge day fills in its prompt and ids.
struct EntryDraft: Identifiable, Hashable {
    let id = UUID()
    var prompt: String?
    var challengeID: String?
    var challengeDay: Int?
}
