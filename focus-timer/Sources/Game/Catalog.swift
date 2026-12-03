import Foundation

/// Everything the room can hold and every skin, with prices. Edit freely: ids must match the art
/// names in the asset catalog (`item-<id>`, `skin-<id>`).
enum Catalog {
    static let items: [DecorItem] = [
        DecorItem(id: "fairy-lights", name: "BUNTING", slot: .garland, price: .pies(6)),
        DecorItem(id: "window-round", name: "ROUND WINDOW", slot: .window, price: .cookies(60)),
        DecorItem(id: "window-arch", name: "ARCHED WINDOW", slot: .window, price: .pies(4)),
        DecorItem(id: "poster-bread", name: "LOAF POSTER", slot: .wallArt, price: .cookies(40)),
        DecorItem(id: "painting-field", name: "MEADOW PAINTING", slot: .wallArt, price: .cookies(75)),
        DecorItem(id: "clock", name: "PIE CLOCK", slot: .wallArt, price: .cookies(90)),
        DecorItem(id: "plant", name: "BIG MONSTERA", slot: .backCorner, price: .cookies(50)),
        DecorItem(id: "floor-lamp", name: "TALL LAMP", slot: .backCorner, price: .cookies(80)),
        DecorItem(id: "lemon-tree", name: "LEMON TREE", slot: .backCorner, price: .pies(5)),
        DecorItem(id: "shelf", name: "BOOKSHELF", slot: .leftWall, price: .cookies(100)),
        DecorItem(id: "cupboard", name: "CUPBOARD", slot: .leftWall, price: .cookies(120)),
        DecorItem(id: "oven", name: "LITTLE STOVE", slot: .leftWall, price: .cookies(150)),
        DecorItem(id: "bed", name: "COSY BED", slot: .rightWall, price: .pies(8)),
        DecorItem(id: "rug-round", name: "ROUND RUG", slot: .rug, price: .cookies(45)),
        DecorItem(id: "rug-stripe", name: "STRIPED RUG", slot: .rug, price: .cookies(70)),
        DecorItem(id: "beanbag", name: "BEANBAG", slot: .frontLeft, price: .cookies(85)),
        DecorItem(id: "side-table", name: "SIDE TABLE", slot: .frontLeft, price: .cookies(55)),
        DecorItem(id: "cactus", name: "POTTED CACTUS", slot: .frontRight, price: .cookies(35)),
        DecorItem(id: "mushroom-lamp", name: "MUSHROOM LAMP", slot: .frontRight, price: .cookies(65)),
    ]

    static let skins: [Skin] = [
        Skin(id: "sourdough", name: "SOURDOUGH", price: nil),
        Skin(id: "blueberry", name: "BLUEBERRY BUN", price: .pies(10)),
        Skin(id: "matcha", name: "MATCHA ROLL", price: .pies(12)),
        Skin(id: "choco", name: "CHOCO LOAF", price: .pies(12)),
        Skin(id: "strawberry", name: "STRAWBERRY TART", price: .pies(15)),
    ]

    static let defaultSkin = skins[0]

    static func item(_ id: String) -> DecorItem? { items.first { $0.id == id } }
    static func skin(_ id: String) -> Skin { skins.first { $0.id == id } ?? defaultSkin }
    static func items(for slot: RoomSlot) -> [DecorItem] { items.filter { $0.slot == slot } }
}
