import Foundation
import SwiftData

/// One quit attempt: from the moment the counter started until a slip ended it. The rates are copied
/// from the profile when the attempt starts, so money and units kept stay correct for past attempts
/// even if the person changes them later in Settings.
@Model
final class Attempt {
    var startedAt: Date
    /// Nil while this is the current attempt.
    var endedAt: Date?
    var unitsPerDay: Double
    var costPerDay: Double
    /// What the person wrote when logging the slip that ended this attempt.
    var note: String?
    @Relationship(deleteRule: .cascade, inverse: \Craving.attempt)
    var cravings: [Craving] = []

    init(startedAt: Date, unitsPerDay: Double, costPerDay: Double) {
        self.startedAt = startedAt
        self.unitsPerDay = unitsPerDay
        self.costPerDay = costPerDay
    }

    var isCurrent: Bool { endedAt == nil }

    /// False once the run has been deleted, so a screen never reads it in the moment before its
    /// query catches up (undoing a restart, deleting counter data).
    var isLive: Bool { !isDeleted && modelContext != nil }

    /// Money and units this attempt kept, at `now` or when it ended.
    func savings(at now: Date) -> Savings {
        Savings(startedAt: startedAt, endedAt: endedAt, unitsPerDay: unitsPerDay, costPerDay: costPerDay, now: now)
    }
}
