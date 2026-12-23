import SwiftUI

/// A number in the Trends tab, worked out per day from the entries.
enum TrendMetric: String, CaseIterable, Identifiable, Hashable {
    case feedSessions, breastfeedTime, breastfeedDay, breastfeedNight, breastfeedSession, bottleAmount, pumpTime, pumpAmount
    case sleepTotal, sleepDay, sleepNight, sleepLongest, naps, napLength, wakeWindow
    case diapers

    var id: String { rawValue }

    enum Section: String, CaseIterable {
        case feed = "Feed", sleep = "Sleep", diaper = "Diaper"
    }

    enum Unit { case count, duration, volume }

    var section: Section {
        switch self {
        case .feedSessions, .breastfeedTime, .breastfeedDay, .breastfeedNight, .breastfeedSession, .bottleAmount, .pumpTime, .pumpAmount: .feed
        case .diapers: .diaper
        default: .sleep
        }
    }

    var title: String {
        switch self {
        case .feedSessions: "Feed Sessions"
        case .breastfeedTime: "Total Breastfeeding"
        case .breastfeedDay: "Daytime Breastfeeding"
        case .breastfeedNight: "Nighttime Breastfeeding"
        case .breastfeedSession: "Breastfeeding Session Length"
        case .bottleAmount: "Bottle Amount"
        case .pumpTime: "Total Pump Time"
        case .pumpAmount: "Pumped Amount"
        case .sleepTotal: "Total Sleep"
        case .sleepDay: "Daytime Sleep"
        case .sleepNight: "Nighttime Sleep"
        case .sleepLongest: "Longest Sleep"
        case .naps: "Daytime Naps"
        case .napLength: "Daytime Nap Length"
        case .wakeWindow: "Wake Window"
        case .diapers: "Diaper Changes"
        }
    }

    var unit: Unit {
        switch self {
        case .feedSessions, .naps, .diapers: .count
        case .bottleAmount, .pumpAmount: .volume
        default: .duration
        }
    }

    /// Per-session averages read "per session"; the rest are daily totals.
    var isPerSession: Bool { [.breastfeedSession, .napLength, .wakeWindow, .sleepLongest].contains(self) }

    /// The activities this metric needs; it is hidden when none is tracked.
    var activities: [TrackedActivity] {
        switch self {
        case .feedSessions: [.breastfeeding, .bottle, .solids, .combo]
        case .breastfeedTime, .breastfeedDay, .breastfeedNight, .breastfeedSession: [.breastfeeding, .combo]
        case .bottleAmount: [.bottle, .combo]
        case .pumpTime, .pumpAmount: [.pumping]
        case .diapers: [.diapers]
        default: [.sleep]
        }
    }

    var icon: String {
        switch section {
        case .feed where self == .breastfeedDay: "icon-sunrise"
        case .feed where self == .breastfeedNight: "icon-night"
        case .feed: self == .pumpTime || self == .pumpAmount ? "icon-pump" : (self == .bottleAmount ? "icon-bottle" : "icon-breastfeed")
        case .sleep:
            switch self {
            case .sleepDay: "icon-sunrise"
            case .sleepNight: "icon-night"
            case .sleepLongest, .napLength: "icon-hourglass"
            case .naps: "icon-nap"
            case .wakeWindow: "icon-clock"
            default: "icon-sleep"
            }
        case .diaper: "icon-diaper"
        }
    }

    func format(_ value: Double, unit volume: VolumeUnit) -> String {
        switch unit {
        case .count: value.formatted(.number.precision(.fractionLength(0...1)))
        case .duration: Format.duration(value, showSeconds: value < 600)
        case .volume: volume.format(value)
        }
    }

    /// The noun after a count: "sessions", "naps", "changes".
    private func noun(_ value: Double) -> String {
        let one = value == 1
        return switch self {
        case .feedSessions: one ? "session" : "sessions"
        case .naps: one ? "nap" : "naps"
        case .diapers: one ? "change" : "changes"
        default: ""
        }
    }

    /// "3 sessions per day", "2h 10m per day", "24m per session". Over one day there is no "per day".
    func headline(_ value: Double, unit volume: VolumeUnit, range: TrendRange) -> String {
        let number = format(value, unit: volume)
        let perDay = range == .day ? "" : " per day"
        if self.unit == .count { return "\(number) \(noun(value))\(perDay)" }
        return isPerSession ? "\(number) per session" : "\(number)\(perDay)"
    }

    /// The short value on a Trends row: "3 sessions", "9m 23s", "24m average".
    func summary(_ value: Double, unit volume: VolumeUnit) -> String {
        let number = format(value, unit: volume)
        if self.unit == .count { return "\(number) \(noun(value))" }
        return isPerSession ? "\(number) average" : number
    }

    /// The tinted background of the change badge, matching the dashboard card of the same family.
    var tint: Color {
        switch self {
        case .pumpTime, .pumpAmount: Theme.Tint.pump
        default:
            switch section {
            case .feed: Theme.Tint.feed
            case .sleep: Theme.Tint.sleep
            case .diaper: Theme.Tint.diaper
            }
        }
    }

    /// The bar color used when a metric has a single series.
    var seriesColor: Color {
        switch self {
        case .pumpTime, .pumpAmount: LogKind.pump.seriesColor
        case .bottleAmount: LogKind.bottle.seriesColor
        default:
            switch section {
            case .feed: LogKind.breastfeed.seriesColor
            case .sleep: LogKind.sleep.seriesColor
            case .diaper: LogKind.diaper.seriesColor
            }
        }
    }

    /// The log kinds whose entries this metric reads.
    var kinds: Set<LogKind> { Set(activities.map(\.kind)) }

    // MARK: Values

    /// The value for one day's entries. Nil when the day has nothing to measure.
    func value(day: Date, entries: [LogEntry], dayStart: Int, dayEnd: Int) -> Double? {
        let calendar = Calendar.current
        let list = entries.filter { calendar.isDate($0.start, inSameDayAs: day) && !$0.isRunning }
        func isDaytime(_ date: Date) -> Bool {
            let minutes = calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
            return minutes >= dayStart && minutes < dayEnd
        }
        let breastfeeds = list.filter { $0.kind == .breastfeed || ($0.kind == .combo && $0.subtype != "bottle") }
        let sleeps = list.filter { $0.kind == .sleep }
        switch self {
        case .feedSessions:
            let n = list.filter(\.kind.isFeed).count
            return n == 0 ? nil : Double(n)
        case .breastfeedTime:
            return sum(breastfeeds.map { $0.duration() })
        case .breastfeedDay:
            return part(breastfeeds, breastfeeds.filter { isDaytime($0.start) }.map { $0.duration() })
        case .breastfeedNight:
            return part(breastfeeds, breastfeeds.filter { !isDaytime($0.start) }.map { $0.duration() })
        case .breastfeedSession:
            return average(breastfeeds.map { $0.duration() })
        case .bottleAmount:
            return sum(list.filter { $0.kind == .bottle || ($0.kind == .combo && $0.subtype == "bottle") }.compactMap(\.amountML))
        case .pumpTime:
            return sum(list.filter { $0.kind == .pump }.map { $0.duration() })
        case .pumpAmount:
            return sum(list.filter { $0.kind == .pump }.compactMap(EntrySummary.pumpTotal))
        case .sleepTotal:
            return sum(sleeps.map { $0.duration() })
        case .sleepDay:
            return part(sleeps, sleeps.filter { isDaytime($0.start) }.map { $0.duration() })
        case .sleepNight:
            return part(sleeps, sleeps.filter { !isDaytime($0.start) }.map { $0.duration() })
        case .sleepLongest:
            return sleeps.map { $0.duration() }.max()
        case .naps:
            let n = sleeps.filter { isDaytime($0.start) }.count
            return sleeps.isEmpty ? nil : Double(n)
        case .napLength:
            return average(sleeps.filter { isDaytime($0.start) }.map { $0.duration() })
        case .wakeWindow:
            let ordered = sleeps.sorted { $0.start < $1.start }
            let gaps = zip(ordered, ordered.dropFirst()).compactMap { pair -> TimeInterval? in
                guard let end = pair.0.end else { return nil }
                let gap = pair.1.start.timeIntervalSince(end)
                return gap > 0 ? gap : nil
            }
            return average(gaps)
        case .diapers:
            let n = list.filter { $0.kind == .diaper }.count
            return n == 0 ? nil : Double(n)
        }
    }

    /// The days of a range that count toward an average: those on or after the profile's first entry.
    /// A week that started yesterday averages over two days, not seven, and a quiet day after tracking
    /// began counts as zero instead of being skipped.
    static func countedDays(_ days: [Date], entries: [LogEntry]) -> [Date] {
        guard let first = entries.map(\.start).min() else { return [] }
        let start = Calendar.current.startOfDay(for: first)
        return days.filter { $0 >= start }
    }

    /// The headline over a range. Totals and counts are summed and divided by every counted day, so
    /// daytime plus nighttime always adds up to the total; per-session values average the days that have one.
    func rangeValue(days: [Date], entries: [LogEntry], dayStart: Int, dayEnd: Int) -> Double? {
        let counted = Self.countedDays(days, entries: entries)
        let values = counted.map { value(day: $0, entries: entries, dayStart: dayStart, dayEnd: dayEnd) }
        guard values.contains(where: { $0 != nil }) else { return nil }
        if isPerSession { return average(values.compactMap { $0 }) }
        return values.reduce(0) { $0 + ($1 ?? 0) } / Double(counted.count)
    }

    /// What a value is made of, averaged over the same counted days: feeds by kind, breastfeeding by side.
    func breakdown(days: [Date], entries: [LogEntry], dayStart: Int, dayEnd: Int) -> [TrendPart] {
        let counted = Self.countedDays(days, entries: entries)
        guard !counted.isEmpty else { return [] }
        let calendar = Calendar.current
        let list = entries.filter { entry in !entry.isRunning && counted.contains { calendar.isDate(entry.start, inSameDayAs: $0) } }
        let n = Double(counted.count)
        switch self {
        case .feedSessions:
            return [LogKind.breastfeed, .bottle, .solids, .combo].compactMap { kind in
                let count = list.filter { $0.kind == kind }.count
                return count == 0 ? nil : TrendPart(title: kind.title, color: kind.seriesColor, value: Double(count) / n)
            }
        case .breastfeedTime, .breastfeedDay, .breastfeedNight:
            let feeds = list.filter { entry in
                guard entry.kind == .breastfeed || (entry.kind == .combo && entry.subtype != "bottle") else { return false }
                if self == .breastfeedTime { return true }
                let minutes = calendar.component(.hour, from: entry.start) * 60 + calendar.component(.minute, from: entry.start)
                return (minutes >= dayStart && minutes < dayEnd) == (self == .breastfeedDay)
            }
            guard !feeds.isEmpty else { return [] }
            let left = Double(feeds.reduce(0) { $0 + $1.seconds(.left) }) / n
            let right = Double(feeds.reduce(0) { $0 + $1.seconds(.right) }) / n
            return [TrendPart(title: "Left", color: LogKind.breastfeed.seriesColor, value: left),
                    TrendPart(title: "Right", color: LogKind.bottle.seriesColor, value: right)]
        default:
            return []
        }
    }

    /// A day or night share of a day's sessions: zero when there were sessions but none in this half.
    private func part(_ all: [LogEntry], _ values: [Double]) -> Double? {
        all.isEmpty ? nil : values.reduce(0, +)
    }

    private func sum(_ values: [Double]) -> Double? {
        values.isEmpty ? nil : values.reduce(0, +)
    }

    private func average(_ values: [Double]) -> Double? {
        values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }
}
