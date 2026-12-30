import Foundation

/// Turns the profile and what has been logged into time, cigarettes, money and minutes.
/// Before the quit date (or with none set) everything is zero.
nonisolated struct QuitMath: Sendable {
    let profile: UserProfile
    /// Cigarettes logged with "I smoked" since the quit date, when the counter kept running.
    let slippedUnits: Int
    let substituteSpend: Double
    /// What the substitutes cost a day, for forecasts.
    var substitutesPerDay = 0.0
    let now: Date

    var quitDate: Date? { profile.quitDate }
    var hasQuit: Bool { quitDate.map { $0 <= now } ?? false }
    var elapsed: TimeInterval { hasQuit ? now.timeIntervalSince(quitDate ?? now) : 0 }
    var days: Double { elapsed / 86_400 }

    var unitsAvoided: Double { max(0, days * Double(profile.perDay) - Double(slippedUnits)) }
    var moneySaved: Double { max(0, unitsAvoided * profile.costPerUnit - substituteSpend) }
    var minutesSaved: Double { unitsAvoided * ProgramConfig.minutesPerUnit }

    /// Seconds until a future quit date, nil when there is none or it has passed.
    var timeUntilQuit: TimeInterval? {
        guard let quitDate, quitDate > now else { return nil }
        return quitDate.timeIntervalSince(now)
    }

    // Per day, for forecasts and the one-year screen.
    var unitsPerDay: Double { Double(profile.perDay) }
    var moneyPerDay: Double { max(0, unitsPerDay * profile.costPerUnit - substitutesPerDay) }
    var minutesPerDay: Double { unitsPerDay * ProgramConfig.minutesPerUnit }
}
