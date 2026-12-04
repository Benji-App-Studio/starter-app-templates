import Foundation
import SwiftData

/// One logged drink. `day` is the local calendar day it was logged on (`DayKey`). The beverage's
/// name, colour and hydration are copied in when it is logged, so editing or deleting a beverage
/// later never rewrites history.
@Model
final class Drink {
    var day: String
    var amountMl: Int
    var loggedAt: Date
    var beverageID: String = "water"
    var name: String = "Water"
    var colorHex: Int = 0x2F9BF0
    var cupRaw: String = "glass"
    var hydration: Int = 100
    var caffeineMg: Int = 0
    var sugary: Bool = false
    var alcohol: Bool = false

    init(day: String, amountMl: Int, loggedAt: Date = .now, beverage: Beverage? = nil) {
        self.day = day
        self.amountMl = amountMl
        self.loggedAt = loggedAt
        if let beverage {
            beverageID = beverage.id
            name = beverage.name
            colorHex = beverage.colorHex
            cupRaw = beverage.cupRaw
            hydration = beverage.hydration
            caffeineMg = beverage.caffeineMg * amountMl / max(beverage.sizeMl, 1)
            sugary = beverage.sugary
            alcohol = beverage.alcohol
        }
    }

    /// The part of the amount that counts towards the goal.
    var hydrationMl: Int { amountMl * hydration / 100 }
    var hex: UInt32 { UInt32(truncatingIfNeeded: colorHex) }
    var cup: CupStyle { CupStyle(rawValue: cupRaw) ?? .glass }
}
