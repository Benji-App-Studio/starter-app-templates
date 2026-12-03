import Foundation

/// Where a new person is between first launch and the Journal. Persisted, so quitting mid-way
/// resumes on the same screen. A purchase anywhere skips straight to `notifications`.
enum Funnel: String, CaseIterable {
    case quiz
    case paywall
    case wheel
    case offer
    case notifications
    case dailyGoal
    case firstMeal
    case app
}
