import Foundation

/// A symptom on a day with its intensity, 1 (mild) to 4 (severe), as the reference's four stars.
struct LoggedSymptom: Codable, Hashable, Sendable {
    var id: String
    var level: Int
}
