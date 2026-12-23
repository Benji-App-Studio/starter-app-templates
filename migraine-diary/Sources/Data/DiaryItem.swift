import Foundation
import SwiftData

/// One tile on a log step: a symptom, trigger, medication or thing to try. Seeded from
/// `ItemCatalog` on first launch; the person can reorder, hide and add their own.
@Model
final class DiaryItem {
    @Attribute(.unique) var uid: String
    var kindRaw: String
    var name: String
    var symbol: String
    var order: Int
    var hidden: Bool
    var custom: Bool

    init(uid: String, kind: ItemKind, name: String, symbol: String, order: Int, hidden: Bool = false, custom: Bool = false) {
        self.uid = uid
        self.kindRaw = kind.rawValue
        self.name = name
        self.symbol = symbol
        self.order = order
        self.hidden = hidden
        self.custom = custom
    }

    var kind: ItemKind { ItemKind(rawValue: kindRaw) ?? .symptom }

    var ref: ItemRef { ItemRef(uid: uid, name: name, symbol: symbol) }
}
