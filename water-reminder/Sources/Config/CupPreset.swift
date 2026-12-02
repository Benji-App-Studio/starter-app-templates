import Foundation

/// A quick-add cup in the accessory shelf.
struct CupPreset: Identifiable, Hashable {
    let id: String
    let label: String
    let amountMl: Int
}
