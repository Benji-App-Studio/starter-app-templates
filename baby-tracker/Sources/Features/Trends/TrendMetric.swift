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
        case .feedSessions: "Feed sessions"
        case .breastfeedTime: "Total breastfeeding"
        case .breastfeedDay: "Daytime breastfeeding"
        case .breastfeedNight: "Nighttime breastfeeding"
        case .breastfeedSession: "Breastfeeding session length"
        case .bottleAmount: "Bottle amount"
        case .pumpTime: "Total pump time"
        case .pumpAmount: "Pumped amount"
        case .sleepTotal: "Total sleep"
        case .sleepDay: "Daytime sleep"
        case .sleepNight: "Nighttime sleep"
        case .sleepLongest: "Longest sleep"
        case .naps: "Daytime naps"
        case .napLength: "Daytime nap length"
        case .wakeWindow: "Wake window"
        case .diapers: "Diaper changes"
        }
    }

    var unit: Unit {
        switch self {
        case .feedSessions, .naps, .diapers: .count
        case .bottleAmount, .pumpAmount: .volume
        default: .duration
        }
    }

    /// These are measured session by session; the rest are daily totals.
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
        if self == .sleepLongest { return "\(number) in one go" }
        return isPerSession ? "\(number) per session" : "\(number)\(perDay)"
    }

    /// The short value on a Trends row: "3 sessions", "9m 23s", "24m average".
    func summary(_ value: Double, unit volume: VolumeUnit) -> String {
        let number = format(value, unit: volume)
        if self.unit == .count { return "\(number) \(noun(value))" }
        return isPerSession && self != .sleepLongest ? "\(number) average" : number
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

    /// The measurements inside one day: one number per session, or a single zero when the day had such
    /// sessions but none in this half of it.
    func samples(in span: DateInterval, book: TrendBook) -> [Double] {
        let list = book.entries(in: span)
        let feeds = list.filter { !$0.isRunning && $0.isAtBreast }
        let sleeps = list.filter { $0.kind == .sleep }
        let naps = sleeps.filter { $0.start >= span.start && book.isDaytime($0.start) && !$0.isRunning }
        return switch self {
        case .feedSessions: list.filter { $0.kind.isFeed && !$0.isRunning }.map { _ in 1 }
        case .breastfeedTime, .breastfeedSession: feeds.map { $0.duration() }
        case .breastfeedDay: half(feeds, of: feeds.filter { book.isDaytime($0.start) }) { $0.duration() }
        case .breastfeedNight: half(feeds, of: feeds.filter { !book.isDaytime($0.start) }) { $0.duration() }
        case .bottleAmount: list.filter { $0.kind == .bottle || ($0.kind == .combo && !$0.isAtBreast) }.compactMap(\.amountML)
        case .pumpTime: list.filter { $0.kind == .pump && !$0.isRunning }.map { $0.duration() }
        case .pumpAmount: list.filter { $0.kind == .pump }.compactMap(EntrySummary.pumpTotal)
        case .sleepTotal: sleeps.map { $0.sleep(in: span, now: book.now) }
        case .sleepDay: half(sleeps, of: sleeps.filter { book.isDaytime($0.start) }) { $0.sleep(in: span, now: book.now) }
        case .sleepNight: half(sleeps, of: sleeps.filter { !book.isDaytime($0.start) }) { $0.sleep(in: span, now: book.now) }
        // A stretch of sleep belongs to the day the baby woke up on, whole.
        case .sleepLongest: sleeps.filter { !$0.isRunning && $0.finish() < span.end }.map { $0.duration() }
        case .naps: half(sleeps, of: naps) { _ in 1 }
        case .napLength: naps.map { $0.duration() }
        case .wakeWindow: book.wakes.filter { $0.at >= span.start && $0.at < span.end }.map(\.awake)
        case .diapers: list.filter { $0.kind == .diaper }.map { _ in 1 }
        }
    }

    private func half(_ all: [LogEntry], of part: [LogEntry], measure: (LogEntry) -> Double) -> [Double] {
        !all.isEmpty && part.isEmpty ? [0] : part.map(measure)
    }

    /// One number for a set of days: the total per day, the average session, or the longest one.
    /// Nil when nothing was logged.
    func value(over spans: [DateInterval], book: TrendBook) -> Double? {
        let all = spans.flatMap { samples(in: $0, book: book) }
        guard !all.isEmpty else { return nil }
        if self == .sleepLongest { return all.max() }
        return all.reduce(0, +) / Double(isPerSession ? all.count : spans.count)
    }

    /// What a value is made of over the same days: feeds by kind, breastfeeding by side.
    func breakdown(over spans: [DateInterval], book: TrendBook) -> [TrendPart] {
        let days = Double(max(1, spans.count))
        let list = spans.flatMap { book.entries(in: $0) }.filter { !$0.isRunning }
        switch self {
        case .feedSessions:
            return LogKind.allCases.filter(\.isFeed).compactMap { kind in
                let count = list.filter { $0.kind == kind }.count
                return count == 0 ? nil : TrendPart(title: kind.title, color: kind.seriesColor, value: Double(count) / days)
            }
        case .breastfeedTime, .breastfeedDay, .breastfeedNight:
            let feeds = list.filter { entry in
                entry.isAtBreast && (self == .breastfeedTime || book.isDaytime(entry.start) == (self == .breastfeedDay))
            }
            guard !feeds.isEmpty else { return [] }
            return [TrendPart(title: "Left", color: LogKind.breastfeed.seriesColor, value: Double(feeds.reduce(0) { $0 + $1.seconds(.left) }) / days),
                    TrendPart(title: "Right", color: LogKind.bottle.seriesColor, value: Double(feeds.reduce(0) { $0 + $1.seconds(.right) }) / days)]
        default:
            return []
        }
    }
}
