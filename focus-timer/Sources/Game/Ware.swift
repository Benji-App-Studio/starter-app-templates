import Foundation

/// Anything the wallet can buy: a piece of furniture, a look or a room.
enum Ware: Equatable, Identifiable {
    case item(DecorItem)
    case skin(Skin)
    case place(RoomPlace)

    var id: String {
        switch self {
        case .item(let item): "item-\(item.id)"
        case .skin(let skin): "skin-\(skin.id)"
        case .place(let place): "place-\(place.id)"
        }
    }

    var name: String {
        switch self {
        case .item(let item): item.name
        case .skin(let skin): skin.name
        case .place(let place): place.name
        }
    }

    var art: String {
        switch self {
        case .item(let item): item.art
        case .skin(let skin): skin.art
        case .place(let place): place.art
        }
    }

    /// Nil for what everyone owns from the start.
    var price: Price? {
        switch self {
        case .item(let item): item.price
        case .skin(let skin): skin.price
        case .place(let place): place.price
        }
    }

    /// Where it goes, on the purchase card.
    var note: String {
        switch self {
        case .item(let item): item.slot.title
        case .skin: "A NEW LOOK"
        case .place: "A SECOND ROOM TO FURNISH"
        }
    }
}
