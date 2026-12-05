import Foundation

struct AwardStatus: Identifiable, Hashable {
    let award: Award
    /// The first day it was earned.
    let earnedOn: Date?
    /// 0...1 towards earning it.
    let progress: Double
    /// Every day (or week start) it was earned again, most recent first.
    let history: [Date]

    var id: String { award.id }
    var isEarned: Bool { earnedOn != nil }
}
