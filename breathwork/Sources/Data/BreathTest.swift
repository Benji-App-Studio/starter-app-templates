import Foundation
import SwiftData

/// How long one slow breath out lasted.
@Model
final class BreathTest {
    var date: Date
    var seconds: Double

    init(date: Date, seconds: Double) {
        self.date = date
        self.seconds = seconds
    }
}
