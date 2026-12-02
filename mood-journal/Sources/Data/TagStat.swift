import Foundation

/// How often a tag was picked in a period, and the mean mood on those days.
struct TagStat: Identifiable, Hashable {
    let tag: String
    let count: Int
    let averageScore: Double

    var id: String { tag }

    /// Tag frequency and mean mood across check-ins, most used first, then by name.
    static func stats(for checkIns: [CheckIn]) -> [TagStat] {
        var totals: [String: (count: Int, sum: Int)] = [:]
        for checkIn in checkIns {
            for tag in checkIn.tags {
                let current = totals[tag] ?? (0, 0)
                totals[tag] = (current.count + 1, current.sum + checkIn.score)
            }
        }
        return totals
            .map { TagStat(tag: $0.key, count: $0.value.count, averageScore: Double($0.value.sum) / Double($0.value.count)) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : $0.tag < $1.tag }
    }
}
