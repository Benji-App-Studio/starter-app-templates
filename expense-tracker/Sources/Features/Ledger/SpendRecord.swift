import Foundation

/// What the budget maths needs from a logged expense. The SwiftData model conforms to it, so the
/// maths stays free of storage and can be checked on its own.
nonisolated protocol SpendRecord {
    var amountCents: Int { get }
    var categoryID: String { get }
    var spentAt: Date { get }
}
