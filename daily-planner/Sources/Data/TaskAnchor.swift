import Foundation

/// The two daily tasks that frame a day, made from the wake and bed times in onboarding.
enum TaskAnchor: String, Codable, Sendable {
    case rise, windDown
}
