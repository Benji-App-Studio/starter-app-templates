import Foundation
import SwiftData

/// Money put from one envelope into another. It counts only in the period of its date; the limits of
/// both envelopes stay as they are, so the next period starts fresh.
@Model
final class EnvelopeMove {
    var id = UUID()
    /// `Category.id` of the envelope it came from and the one it went to.
    var fromID = UUID()
    var toID = UUID()
    var amount = 0.0
    var date = Date.now

    init(from: Category, to: Category, amount: Double, date: Date) {
        self.fromID = from.id
        self.toID = to.id
        self.amount = amount
        self.date = date
    }
}
