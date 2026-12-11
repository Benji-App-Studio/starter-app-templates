import Foundation

/// One medication taken during an attack: how much, when, and how the person felt it went.
struct MedTaken: Codable, Hashable, Identifiable, Sendable {
    var item: ItemRef
    /// Doses, in steps of a half.
    var amount: Double
    var takenAt: Date
    var rating: ReliefRating = .notRated

    var id: String { item.uid }

    var amountText: String {
        amount == amount.rounded() ? "\(Int(amount))" : amount.formatted(.number.precision(.fractionLength(1)))
    }
}
