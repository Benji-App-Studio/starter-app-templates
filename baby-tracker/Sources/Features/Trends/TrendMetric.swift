import Foundation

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
        case .feed: self == .pumpTime || self == .pumpAmount ? "icon-pump" : (self == .bottleAmount ? "icon-bottle" : "icon-breastfeed")
        case .sleep: "icon-sleep"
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

    /// "3 sessions per day", "2h 10m per day", "24m per session".
    func headline(_ value: Double, unit volume: VolumeUnit) -> String {
        let number = format(value, unit: volume)
        switch self {
        case .feedSessions: return "\(number) sessions per day"
        case .naps: return "\(number) naps per day"
        case .diapers: return "\(number) changes per day"
        default: return "\(number) \(isPerSession ? "per session" : "per day")"
        }
    }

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
            return sum(breastfeeds.filter { isDaytime($0.start) }.map { $0.duration() })
        case .breastfeedNight:
            return sum(breastfeeds.filter { !isDaytime($0.start) }.map { $0.duration() })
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
            return sum(sleeps.filter { isDaytime($0.start) }.map { $0.duration() })
        case .sleepNight:
            return sum(sleeps.filter { !isDaytime($0.start) }.map { $0.duration() })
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

    /// The headline over a range: the mean of the days that have a value.
    func rangeValue(days: [Date], entries: [LogEntry], dayStart: Int, dayEnd: Int) -> Double? {
        average(days.compactMap { value(day: $0, entries: entries, dayStart: dayStart, dayEnd: dayEnd) })
    }

    private func sum(_ values: [Double]) -> Double? {
        values.isEmpty ? nil : values.reduce(0, +)
    }

    private func average(_ values: [Double]) -> Double? {
        values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }
}
