import Foundation

/// Counts and totals for a set of entries, used by History's day summary and by Trends.
enum DayStats {
    static func on(_ day: Date, _ entries: [LogEntry]) -> [LogEntry] {
        let calendar = Calendar.current
        return entries.filter { calendar.isDate($0.start, inSameDayAs: day) }
    }

    /// One summary line per kind that has entries, in the order of `LogKind.allCases`.
    static func summary(_ entries: [LogEntry], unit: VolumeUnit) -> [(kind: LogKind, count: Int, detail: String)] {
        LogKind.allCases.compactMap { kind in
            let list = entries.filter { $0.kind == kind }
            guard !list.isEmpty else { return nil }
            return (kind, list.count, detail(kind, list, unit: unit))
        }
    }

    static func detail(_ kind: LogKind, _ list: [LogEntry], unit: VolumeUnit) -> String {
        switch kind {
        case .breastfeed:
            let left = list.reduce(0) { $0 + $1.seconds(.left) }, right = list.reduce(0) { $0 + $1.seconds(.right) }
            return "\(Format.duration(TimeInterval(left + right))) total, \(Format.duration(TimeInterval(left))) left, \(Format.duration(TimeInterval(right))) right"
        case .bottle, .hydration:
            let total = list.compactMap(\.amountML).reduce(0, +)
            return total > 0 ? "\(unit.format(total)) total" : ""
        case .pump:
            let total = list.compactMap(EntrySummary.pumpTotal).reduce(0, +)
            let time = list.reduce(0) { $0 + $1.duration() }
            return [Format.duration(time, showSeconds: false), total > 0 ? unit.format(total) : ""].filter { !$0.isEmpty }.joined(separator: ", ")
        case .diaper:
            let kinds = DiaperKind.allCases.compactMap { kind -> String? in
                let n = list.filter { $0.tags.contains(kind.rawValue) }.count
                return n > 0 ? "\(n) \(kind.rawValue)" : nil
            }
            return kinds.joined(separator: ", ")
        case .sleep, .parentSleep:
            return "\(Format.duration(list.reduce(0) { $0 + $1.duration() }, showSeconds: false)) total"
        case .solids:
            return Array(Set(list.flatMap { $0.foods.map(\.name) })).sorted().joined(separator: ", ")
        case .growth:
            // A measurement has no total: show the newest one of the day.
            return list.max { $0.start < $1.start }.map { EntrySummary.detail($0, unit: unit) } ?? ""
        default:
            return ""
        }
    }
}
