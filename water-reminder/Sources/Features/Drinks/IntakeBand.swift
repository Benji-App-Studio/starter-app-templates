import Foundation

/// One colour layer in the character: everything drunk of one beverage today.
struct IntakeBand: Identifiable, Hashable {
    let id: String
    let colorHex: UInt32
    let hydrationMl: Int
}
