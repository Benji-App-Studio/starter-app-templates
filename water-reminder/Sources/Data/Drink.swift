import Foundation
import SwiftData

/// One logged drink. `day` is the local calendar day it was logged on (`DayKey`), stored so a drink
/// stays on its day even if the phone's time zone changes later.
@Model
final class Drink {
    var day: String
    var amountMl: Int
    var loggedAt: Date

    init(day: String, amountMl: Int, loggedAt: Date = .now) {
        self.day = day
        self.amountMl = amountMl
        self.loggedAt = loggedAt
    }
}
