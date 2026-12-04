import Foundation

/// Builds the numbers screens show from the profile and the logged rows.
enum Tally {
    static func math(profile: UserProfile, slips: [Slip], substitutes: [Substitute], now: Date) -> QuitMath {
        let since = profile.quitDate ?? .distantFuture
        let slipped = slips.filter { !$0.restarted && $0.date >= since }.reduce(0) { $0 + $1.count }
        let spend = substitutes.reduce(0) { $0 + $1.spent(until: now) }
        return QuitMath(profile: profile, slippedUnits: slipped, substituteSpend: spend, now: now)
    }

    static func snapshot(math: QuitMath, cravings: [CravingLog], checkIns: Int, breaths: Int, articles: Int, trophies: Int) -> ProgressSnapshot {
        ProgressSnapshot(
            days: math.days,
            money: math.moneySaved,
            units: math.unitsAvoided,
            hours: math.minutesSaved / 60,
            cravings: cravings.filter(\.overcome).count,
            checkIns: checkIns,
            breaths: breaths,
            articles: articles,
            trophies: trophies
        )
    }
}
