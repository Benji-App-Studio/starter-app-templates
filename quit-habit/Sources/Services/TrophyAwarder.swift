import Foundation
import SwiftData

/// The one place trophies are written. Each trophy is won once; winning queues its celebration.
enum TrophyAwarder {
    /// Returns true when the trophy is new. `celebrate` is false for trophies shown inline
    /// (onboarding's own trophy pages).
    @discardableResult
    static func award(_ trophy: Trophy, in context: ModelContext, celebrations: Celebrations?, date: Date = .now, celebrate: Bool = true) -> Bool {
        let id = trophy.rawValue
        let existing = FetchDescriptor<TrophyUnlock>(predicate: #Predicate { $0.trophyID == id })
        guard ((try? context.fetchCount(existing)) ?? 0) == 0 else { return false }
        context.insert(TrophyUnlock(trophyID: id, date: date))
        try? context.save()
        if celebrate {
            celebrations?.enqueue(.trophy(TrophyWin(trophy: trophy, date: date)))
        }
        return true
    }
}
