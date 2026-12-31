import Foundation

/// Counts and totals for a set of entries inside a span of time, used by History, the Summary and Trends.
/// A sleep that crosses midnight counts on both days, each with its own share.
enum DayStats {
    /// The calendar day, 23 or 25 hours long when the clocks change.
    static func span(of day: Date) -> DateInterval {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: day)
        return DateInterval(start: start, end: calendar.date(byAdding: .day, value: 1, to: start) ?? start)
    }

    static func on(_ day: Date, _ entries: [LogEntry], now: Date = .now) -> [LogEntry] {
        within(span(of: day), entries, now: now)
    }

    static func within(_ span: DateInterval, _ entries: [LogEntry], now: Date = .now) -> [LogEntry] {
        entries.filter { $0.falls(in: span, now: now) }
    }

    /// One summary per kind that has entries, in the order of `LogKind.allCases`.
    static func summary(_ entries: [LogEntry], in span: DateInterval, units: Units, now: Date = .now) -> [KindTotal] {
        LogKind.allCases.compactMap { kind in
            let list = entries.filter { $0.kind == kind }
            guard !list.isEmpty else { return nil }
            return KindTotal(kind: kind, count: list.count, lines: lines(kind, list, in: span, units: units, now: now))
        }
    }

    private static func lines(_ kind: LogKind, _ list: [LogEntry], in span: DateInterval, units: Units, now: Date) -> [String] {
        switch kind {
        case .breastfeed: return sides(list, now: now)
        case .combo:
            let bottle = list.compactMap(\.amountML).reduce(0, +)
            return sides(list, now: now) + (bottle > 0 ? ["\(units.volume.format(bottle)) bottle"] : [])
        case .bottle, .hydration:
            let total = list.compactMap(\.amountML).reduce(0, +)
            return total > 0 ? ["\(units.volume.format(total)) total"] : []
        case .pump:
            let total = list.compactMap(EntrySummary.pumpTotal).reduce(0, +)
            let time = list.reduce(0) { $0 + $1.duration(at: now) }
            return (time > 0 ? [Format.duration(time, showSeconds: false)] : []) + (total > 0 ? [units.volume.format(total)] : [])
        case .diaper:
            return DiaperKind.allCases.compactMap { kind in
                let count = list.filter { $0.tags.contains(kind.rawValue) }.count
                return count > 0 ? "\(count) \(kind.title.lowercased())" : nil
            }
        case .sleep, .parentSleep:
            return ["\(Format.duration(list.reduce(0) { $0 + $1.sleep(in: span, now: now) }, showSeconds: false)) total"]
        case .solids, .nutrition:
            let foods = Set(list.flatMap { $0.foods.map(\.name) }).sorted()
            return foods.isEmpty ? [] : [foods.joined(separator: ", ")]
        case .growth:
            // A measurement has no total: show the newest one.
            return list.max { $0.start < $1.start }.map { [EntrySummary.detail($0, units: units)] } ?? []
        default:
            return []
        }
    }

    private static func sides(_ list: [LogEntry], now: Date) -> [String] {
        let left = list.reduce(0) { $0 + $1.seconds(.left, at: now) }, right = list.reduce(0) { $0 + $1.seconds(.right, at: now) }
        guard left + right > 0 else { return [] }
        return ["\(Format.duration(TimeInterval(left + right))) total",
                "\(Format.duration(TimeInterval(left))) left",
                "\(Format.duration(TimeInterval(right))) right"]
    }
}
