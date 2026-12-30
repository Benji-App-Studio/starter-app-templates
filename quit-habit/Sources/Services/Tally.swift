import Foundation
import SwiftData

/// Builds the numbers screens show from the profile and the logged rows.
enum Tally {
    static func math(profile: UserProfile, slips: [Slip], substitutes: [Substitute], now: Date) -> QuitMath {
        let since = profile.quitDate ?? .distantFuture
        let slipped = slips.filter { !$0.restarted && $0.date >= since }.reduce(0) { $0 + $1.count }
        let spend = substitutes.reduce(0) { $0 + $1.spent(until: now) }
        return QuitMath(profile: profile, slippedUnits: slipped, substituteSpend: spend,
                        substitutesPerDay: substitutes.reduce(0) { $0 + $1.costPerDay }, now: now)
    }

    /// How far a challenge is, 0…1. Money counts from the day it was set, or from the quit day when that
    /// comes later, with slips and substitutes taken off; a restarted counter takes nothing back.
    static func progress(of challenge: Challenge, profile: UserProfile, slips: [Slip], substitutes: [Substitute], now: Date) -> Double {
        switch challenge.kindValue {
        case .budget:
            guard let budget = challenge.budget, budget > 0 else { return 0 }
            let quitDates = [profile.quitDate].compactMap(\.self) + slips.compactMap(\.previousQuitDate)
            guard let firstQuit = quitDates.min(), firstQuit <= now else { return 0 }
            let start = max(challenge.createdAt, firstQuit)
            let units = now.timeIntervalSince(start) / 86_400 * Double(profile.perDay)
                - Double(slips.filter { $0.date >= start }.reduce(0) { $0 + $1.count })
            let spend = substitutes.reduce(0) { $0 + $1.spent(since: start, until: now) }
            return min(1, max(0, (units * profile.costPerUnit - spend) / budget))
        case .date:
            guard let target = challenge.targetDate else { return 0 }
            let total = target.timeIntervalSince(challenge.createdAt)
            return total > 0 ? min(1, max(0, now.timeIntervalSince(challenge.createdAt) / total)) : 1
        }
    }

    /// The same numbers read straight from the store, for work outside a view.
    static func snapshot(profile: UserProfile, in context: ModelContext, now: Date) -> ProgressSnapshot {
        func count<Row: PersistentModel>(_ type: Row.Type) -> Int { (try? context.fetchCount(FetchDescriptor<Row>())) ?? 0 }
        let math = math(profile: profile, slips: (try? context.fetch(FetchDescriptor<Slip>())) ?? [],
                        substitutes: (try? context.fetch(FetchDescriptor<Substitute>())) ?? [], now: now)
        return snapshot(math: math, cravings: (try? context.fetch(FetchDescriptor<CravingLog>())) ?? [],
                        checkIns: count(CheckIn.self), breaths: count(BreathSession.self),
                        articles: count(ArticleRead.self), trophies: count(TrophyUnlock.self))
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
