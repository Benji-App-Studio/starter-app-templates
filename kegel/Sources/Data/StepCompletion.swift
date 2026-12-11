import Foundation
import SwiftData

/// A non-timed plan step done on a day: the guide, the muscle check or the knowledge check.
@Model
final class StepCompletion {
    var date: Date
    /// `PlanStep` raw value.
    var step: String

    init(date: Date = .now, step: PlanStep) {
        self.date = date
        self.step = step.rawValue
    }
}
