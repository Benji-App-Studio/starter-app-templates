import Foundation
import SwiftData

/// One weigh-in, always stored in kilograms. Units are a display choice.
@Model
final class WeightEntry {
    var date: Date
    var kilograms: Double

    init(date: Date, kilograms: Double) {
        self.date = date
        self.kilograms = kilograms
    }
}
