import Foundation

/// A symptom on a day and how strong it was, 1 (a little) to 4 (very strong).
struct LoggedSymptom: Codable, Hashable, Sendable {
    var id: String
    var level: Int
}
