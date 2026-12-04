import Foundation

/// The overall tier at the end of one week.
struct RankHistoryPoint: Identifiable, Hashable {
    let weekStart: Date
    let tier: RankTier

    var id: Date { weekStart }
}
