import Foundation

/// One piece of furniture in the catalog. `art` names an image in the asset catalog.
struct DecorItem: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let slot: RoomSlot
    let price: Price
    /// How far down the art its light sits, 0 to 1. Lights glow while the room is dark.
    var glow: Double?

    var art: String { "item-\(id)" }
}
