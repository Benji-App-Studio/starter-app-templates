import Foundation

/// One piece of furniture in the catalog. `art` names an image in the asset catalog.
struct DecorItem: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let slot: RoomSlot
    let price: Price

    var art: String { "item-\(id)" }
}
