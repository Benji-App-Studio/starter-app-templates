import Foundation
import SwiftData

/// A finished focus session and what it baked. Breaks and burnt batches are not stored.
@Model
final class FocusSession {
    /// Focused minutes: the planned time and any extra the oven stayed on.
    var minutes: Int
    var startedAt: Date
    /// When the batch was done, also when the app was closed at the time.
    var endedAt: Date
    var cookies: Int = 0
    var pies: Int = 0
    /// What it was for. Empty for a session without a tag.
    var tag: String = ""

    init(minutes: Int, startedAt: Date, endedAt: Date, cookies: Int, pies: Int, tag: String = "") {
        self.minutes = minutes
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.cookies = cookies
        self.pies = pies
        self.tag = tag
    }
}
