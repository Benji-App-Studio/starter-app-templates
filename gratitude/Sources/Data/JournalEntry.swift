import Foundation
import SwiftData

/// One journal page: the prompt it answers, what was written, the paper colour and any photos.
@Model
final class JournalEntry {
    var date: Date
    var prompt: String
    var text: String
    /// Index into `Theme.Pastel.all`.
    var paper: Int
    var createdAt: Date
    /// Set when the entry was written for a challenge day.
    var challengeID: String?
    var challengeDay: Int?
    @Relationship(deleteRule: .cascade, inverse: \EntryPhoto.entry) var photos: [EntryPhoto] = []

    init(date: Date = .now, prompt: String, text: String, paper: Int = 0,
         challengeID: String? = nil, challengeDay: Int? = nil) {
        self.date = date
        self.prompt = prompt
        self.text = text
        self.paper = paper
        self.createdAt = .now
        self.challengeID = challengeID
        self.challengeDay = challengeDay
    }

    var sortedPhotos: [EntryPhoto] {
        photos.sorted { $0.order < $1.order }
    }
}
