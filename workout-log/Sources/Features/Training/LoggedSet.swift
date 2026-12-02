import Foundation

/// A checked set as history shows it.
struct LoggedSet: Hashable {
    let setNumber: Int
    let weightKg: Double?
    let reps: Int?
    let isPR: Bool
}
