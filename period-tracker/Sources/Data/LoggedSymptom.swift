import Foundation

/// A symptom on a day with its intensity, 1 (mild) to 4 (severe), shown as four stars.
struct LoggedSymptom: Codable, Hashable, Sendable {
    var id: String
    var level: Int
}
