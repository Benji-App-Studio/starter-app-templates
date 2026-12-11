import Foundation
import SwiftData

/// One finished (or stopped after 30 seconds) breathing session.
@Model
final class BreathSession {
    var date: Date
    /// Exercise or routine id from `Catalog`.
    var sourceID: String
    var title: String
    var seconds: Int
    var breaths: Int

    init(date: Date, sourceID: String, title: String, seconds: Int, breaths: Int) {
        self.date = date
        self.sourceID = sourceID
        self.title = title
        self.seconds = seconds
        self.breaths = breaths
    }
}
