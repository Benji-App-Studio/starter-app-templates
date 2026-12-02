import Foundation
import SwiftData

/// A finished focus session. Breaks and sessions ended early are not stored.
@Model
final class FocusSession {
    /// What the user was working on, e.g. "Deep work".
    var label: String
    /// Focused minutes, as planned when the session started.
    var minutes: Int
    var startedAt: Date
    /// The planned end, also when the app was closed at the time.
    var endedAt: Date

    init(label: String, minutes: Int, startedAt: Date, endedAt: Date) {
        self.label = label
        self.minutes = minutes
        self.startedAt = startedAt
        self.endedAt = endedAt
    }
}
