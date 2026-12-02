import Foundation
import SwiftData

/// A craving the person got through, logged from the craving screen.
@Model
final class Craving {
    var createdAt: Date
    /// Id from `CravingTrigger.all`, or nil when the question was skipped.
    var trigger: String?
    /// How long the breathing ran, 0 when it was skipped.
    var breathingSeconds: Int
    var attempt: Attempt?

    init(createdAt: Date = .now, trigger: String?, breathingSeconds: Int, attempt: Attempt?) {
        self.createdAt = createdAt
        self.trigger = trigger
        self.breathingSeconds = breathingSeconds
        self.attempt = attempt
    }
}
