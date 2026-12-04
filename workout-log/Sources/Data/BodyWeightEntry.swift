import Foundation
import SwiftData

/// One weigh-in, in kilograms. The newest entry is the current body weight the ranks use.
@Model
final class BodyWeightEntry {
    var date: Date
    var kg: Double

    init(date: Date = .now, kg: Double) {
        self.date = date
        self.kg = kg
    }
}
