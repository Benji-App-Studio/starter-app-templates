import Foundation
import SwiftData

/// "I smoked": how many, a note, and whether the counter restarted. When it restarted, the old quit
/// date is kept so Undo can put it back.
@Model
final class Slip {
    var date: Date
    var count: Int
    var note: String
    var restarted: Bool
    var previousQuitDate: Date?

    init(date: Date = .now, count: Int, note: String, restarted: Bool, previousQuitDate: Date?) {
        self.date = date
        self.count = count
        self.note = note
        self.restarted = restarted
        self.previousQuitDate = previousQuitDate
    }
}
