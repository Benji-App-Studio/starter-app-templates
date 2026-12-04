import Foundation
import SwiftData

/// A finished guided journal: one answer per prompt of its kind.
@Model
final class JournalEntry {
    var id: UUID = UUID()
    var date: Date = Date.now
    /// `JournalKind` raw value.
    var kindRaw: String = JournalKind.gratitude.rawValue
    var answers: [String] = []

    init(date: Date, kind: JournalKind, answers: [String]) {
        self.date = date
        self.kindRaw = kind.rawValue
        self.answers = answers
    }

    var kind: JournalKind { JournalKind(rawValue: kindRaw) ?? .gratitude }
}
