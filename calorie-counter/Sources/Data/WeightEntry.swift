import Foundation
import SwiftData

/// One weigh-in, always stored in kilograms.
@Model
final class WeightEntry {
    var date: Date
    var kg: Double

    init(date: Date, kg: Double) {
        self.date = date
        self.kg = kg
    }
}
