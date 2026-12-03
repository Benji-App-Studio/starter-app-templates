import Foundation
import SwiftData

/// Glasses of water drunk on one day (one row per day).
@Model
final class WaterLog {
    var day: Int
    var glasses: Int

    init(day: Int, glasses: Int) {
        self.day = day
        self.glasses = glasses
    }
}
