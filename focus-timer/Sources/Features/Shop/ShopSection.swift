import Foundation

/// The shelves of the shop.
enum ShopSection: String, CaseIterable {
    case furniture, looks, rooms

    var title: String { rawValue.uppercased() }

    var wares: [Ware] {
        switch self {
        case .furniture: Catalog.items.map(Ware.item)
        case .looks: Catalog.skins.map(Ware.skin)
        case .rooms: RoomPlace.allCases.map(Ware.place)
        }
    }
}
