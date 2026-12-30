import Foundation

/// One honest line about a period: the activity whose cards differ most in mood from the rest. It
/// needs enough cards on both sides and a clear difference, or there is nothing to say.
struct MoodInsight {
    let activity: Activity
    let isHigher: Bool
    let with: Int
    let without: Int

    private static let minimumCards = 4
    private static let minimumGap = 0.4

    init?(_ checkIns: [CheckIn]) {
        let candidates = Set(checkIns.flatMap(\.activities)).sorted().compactMap { id -> (id: String, gap: Double, with: Int)? in
            let with = checkIns.filter { $0.activities.contains(id) }
            let without = checkIns.filter { !$0.activities.contains(id) }
            guard with.count >= Self.minimumCards, without.count >= Self.minimumCards else { return nil }
            return (id, Self.average(with) - Self.average(without), with.count)
        }
        guard let best = candidates.max(by: { abs($0.gap) < abs($1.gap) }), abs(best.gap) >= Self.minimumGap,
              let activity = Activity.named(best.id) else { return nil }
        self.activity = activity
        isHigher = best.gap > 0
        with = best.with
        without = checkIns.count - best.with
    }

    private static func average(_ checkIns: [CheckIn]) -> Double {
        Double(checkIns.map(\.mood).reduce(0, +)) / Double(checkIns.count)
    }
}
