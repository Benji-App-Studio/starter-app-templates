import Foundation

/// The user's focus preferences. The onboarding answers become the first values; Settings refines them.
struct FocusSettings: Codable, Equatable {
    /// Where the dial starts, 5–60.
    var focusMinutes: Int
    var breakMinutes: Int
    /// Finished sessions that count as a full day.
    var dailyGoal: Int
    /// Notify when a session or break ends. Only true after permission was granted.
    var alerts: Bool

    static let focusRange = 5...60
    static let focusStep = 5
    static let breakRange = 5...30
    static let breakStep = 5
    static let goalRange = 1...12

    /// Defaults from the onboarding answers: 25 minutes and 4 sessions when unanswered, a
    /// 10-minute break for sessions of 45 minutes or more.
    init(answers: [String: String]) {
        let focus = Int(answers[OnboardingConfig.QuestionID.sessionLength] ?? "") ?? 25
        let goal = Int(answers[OnboardingConfig.QuestionID.dailyGoal] ?? "") ?? 4
        focusMinutes = focus.clamped(to: Self.focusRange)
        breakMinutes = focusMinutes >= 45 ? 10 : 5
        dailyGoal = goal.clamped(to: Self.goalRange)
        alerts = false
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
