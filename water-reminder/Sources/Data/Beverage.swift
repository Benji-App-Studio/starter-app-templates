import Foundation
import SwiftData

/// A drink the person can log, shown in Home's carousel when `enabled`. Seeded from `BeverageCatalog`.
@Model
final class Beverage {
    @Attribute(.unique) var id: String
    var name: String
    var sizeMl: Int
    var hydration: Int
    var caffeineMg: Int
    var sugary: Bool
    var alcohol: Bool
    var cupRaw: String
    var colorHex: Int
    var enabled: Bool
    var order: Int
    var free: Bool
    var isCustom: Bool

    init(id: String, name: String, sizeMl: Int, hydration: Int, caffeineMg: Int, sugary: Bool, alcohol: Bool,
         cup: CupStyle, colorHex: UInt32, enabled: Bool, order: Int, free: Bool, isCustom: Bool) {
        self.id = id
        self.name = name
        self.sizeMl = sizeMl
        self.hydration = hydration
        self.caffeineMg = caffeineMg
        self.sugary = sugary
        self.alcohol = alcohol
        self.cupRaw = cup.rawValue
        self.colorHex = Int(colorHex)
        self.enabled = enabled
        self.order = order
        self.free = free
        self.isCustom = isCustom
    }

    var cup: CupStyle {
        get { CupStyle(rawValue: cupRaw) ?? .glass }
        set { cupRaw = newValue.rawValue }
    }

    var hex: UInt32 { UInt32(truncatingIfNeeded: colorHex) }
}
