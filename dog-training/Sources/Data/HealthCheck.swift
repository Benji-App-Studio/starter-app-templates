import Foundation
import SwiftData

/// One day's health check-in: mood, activity, symptoms and feeding, plus a note. For the owner's
/// own record; it is not veterinary advice.
@Model
final class HealthCheck {
    var day: Date
    var mood: String
    var activity: String
    /// Comma separated `HealthConfig.symptoms` ids.
    var symptoms: String
    var feeding: String
    var note: String

    init(day: Date, mood: String, activity: String, symptoms: String, feeding: String, note: String = "") {
        self.day = day
        self.mood = mood
        self.activity = activity
        self.symptoms = symptoms
        self.feeding = feeding
        self.note = note
    }
}
