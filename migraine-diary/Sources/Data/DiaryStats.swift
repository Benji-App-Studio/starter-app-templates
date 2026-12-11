import Foundation

/// Plain counts from the person's own records for one window. Descriptive only: it says what was
/// logged, never what causes what.
struct DiaryStats {
    let attacks: [Attack]
    let start: Date
    let end: Date
    private let calendar = Calendar.current

    init(attacks all: [Attack], from start: Date?, to end: Date = .now) {
        let earliest = all.map(\.start).min() ?? end
        let from = Calendar.current.startOfDay(for: start ?? earliest)
        self.start = from
        self.end = end
        attacks = all.filter { $0.start >= from && $0.start <= end }.sorted { $0.start < $1.start }
    }

    init(attacks all: [Attack], period: ReportPeriod, now: Date = .now) {
        self.init(attacks: all, from: period.start(now: now), to: now)
    }

    var count: Int { attacks.count }
    var isEmpty: Bool { attacks.isEmpty }

    /// Whole days in the window, at least one.
    var dayCount: Int {
        max((calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: end)).day ?? 0) + 1, 1)
    }

    /// Days touched by an attack (an attack across midnight counts both days).
    var attackDays: Set<Date> {
        var days = Set<Date>()
        for attack in attacks {
            var day = calendar.startOfDay(for: attack.start)
            let last = calendar.startOfDay(for: attack.end ?? min(end, .now))
            while day <= last {
                days.insert(day)
                guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
                day = next
            }
        }
        return days
    }

    var medicationDays: Set<Date> {
        Set(attacks.flatMap { $0.medications.map { calendar.startOfDay(for: $0.takenAt) } })
    }

    var averagePain: Double? {
        let values = attacks.compactMap(\.pain)
        guard !values.isEmpty else { return nil }
        return Double(values.reduce(0, +)) / Double(values.count)
    }

    var averageDuration: TimeInterval? {
        let finished = attacks.filter { !$0.isOngoing }
        guard !finished.isEmpty else { return nil }
        return finished.map { $0.duration() }.reduce(0, +) / Double(finished.count)
    }

    /// Attacks per week across the window, oldest first.
    var weekly: [BucketCount] {
        bucket(by: .weekOfYear, label: { $0.formatted(.dateTime.day().month(.abbreviated)) })
    }

    /// Attacks per month across the window, oldest first.
    var monthly: [BucketCount] {
        bucket(by: .month, label: { $0.formatted(.dateTime.month(.abbreviated).year(.twoDigits)) })
    }

    /// Medication days per week, oldest first.
    var weeklyMedicationDays: [BucketCount] {
        let days = medicationDays
        return buckets(by: .weekOfYear).map { interval in
            BucketCount(label: interval.start.formatted(.dateTime.day().month(.abbreviated)), date: interval.start,
                        count: days.filter { interval.contains($0) }.count)
        }
    }

    var topTriggers: [CountedItem] { rank(attacks.flatMap(\.triggers)) }
    var topSymptoms: [CountedItem] { rank(attacks.flatMap(\.symptoms)) }

    var medicationsUsed: [CountedItem] { rank(attacks.flatMap { $0.medications.map(\.item) }) }

    /// Medications and other things tried, with how the person rated them.
    var helpful: [HelpfulItem] {
        var tally: [String: (symbol: String, ratings: [ReliefRating])] = [:]
        for attack in attacks {
            for med in attack.medications { tally[med.item.name, default: (med.item.symbol, [])].ratings.append(med.rating) }
            for relief in attack.reliefs { tally[relief.item.name, default: (relief.item.symbol, [])].ratings.append(relief.rating) }
        }
        return tally.map { name, value in
            HelpfulItem(name: name, symbol: value.symbol,
                        helped: value.ratings.filter { $0 == .helped }.count,
                        somewhat: value.ratings.filter { $0 == .somewhat }.count,
                        didntHelp: value.ratings.filter { $0 == .didntHelp }.count)
        }
        .filter { $0.rated > 0 }
        .sorted { ($0.helped, $0.rated, $1.name) > ($1.helped, $1.rated, $0.name) }
    }

    /// When attacks started: night, morning, afternoon, evening.
    var timeOfDay: [CountedItem] {
        let parts: [(String, String, ClosedRange<Int>)] = [
            ("Night", "moon", 0...5), ("Morning", "sunrise", 6...11),
            ("Afternoon", "sun.max", 12...17), ("Evening", "sunset", 18...23),
        ]
        return parts.map { name, symbol, hours in
            CountedItem(name: name, symbol: symbol,
                        count: attacks.filter { hours.contains(calendar.component(.hour, from: $0.start)) }.count)
        }
    }

    /// Starts per weekday, in the calendar's week order.
    var weekdays: [CountedItem] {
        let symbols = calendar.shortWeekdaySymbols
        let order = (0..<7).map { (calendar.firstWeekday - 1 + $0) % 7 }
        return order.map { index in
            CountedItem(name: symbols[index], symbol: "calendar",
                        count: attacks.filter { calendar.component(.weekday, from: $0.start) == index + 1 }.count)
        }
    }

    var zones: [CountedItem] {
        let all = attacks.flatMap(\.zones)
        return PainZone.allCases.compactMap { zone in
            let count = all.filter { $0 == zone }.count
            return count > 0 ? CountedItem(name: zone.title, symbol: "circle.fill", count: count) : nil
        }
        .sorted { $0.count > $1.count }
    }

    /// Highest pain recorded on each day, for the calendar. Days whose records have no pain are left
    /// out; `attackDays` still has them.
    var painByDay: [Date: Int] {
        var result: [Date: Int] = [:]
        for attack in attacks {
            guard let pain = attack.pain else { continue }
            var day = calendar.startOfDay(for: attack.start)
            let last = calendar.startOfDay(for: attack.end ?? min(end, .now))
            while day <= last {
                result[day] = max(result[day] ?? pain, pain)
                guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
                day = next
            }
        }
        return result
    }

    // MARK: Helpers

    private func rank(_ items: [ItemRef]) -> [CountedItem] {
        var counts: [String: (String, Int)] = [:]
        for item in items {
            counts[item.name, default: (item.symbol, 0)].1 += 1
        }
        return counts.map { CountedItem(name: $0.key, symbol: $0.value.0, count: $0.value.1) }
            .sorted { ($0.count, $1.name) > ($1.count, $0.name) }
    }

    private func buckets(by component: Calendar.Component) -> [DateInterval] {
        var result: [DateInterval] = []
        guard var cursor = calendar.dateInterval(of: component, for: start)?.start else { return [] }
        while cursor <= end {
            guard let interval = calendar.dateInterval(of: component, for: cursor) else { break }
            result.append(interval)
            cursor = interval.end
        }
        return result
    }

    private func bucket(by component: Calendar.Component, label: (Date) -> String) -> [BucketCount] {
        buckets(by: component).map { interval in
            BucketCount(label: label(interval.start), date: interval.start,
                        count: attacks.filter { interval.contains($0.start) }.count)
        }
    }
}
