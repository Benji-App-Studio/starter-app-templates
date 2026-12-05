import Foundation

/// Local cycle prediction from logged period days. Pure: give it the days and the person's
/// defaults, get a snapshot. Averages use the last six completed cycles; with none logged it falls
/// back to the lengths given in onboarding. Ovulation is placed 14 days before the next period and
/// the fertile window runs from five days before it to one day after.
struct CycleMath: Sendable {
    let periods: [PeriodSpan]
    /// Completed cycle lengths, oldest first (start to next start).
    let cycleLengths: [Int]
    let averageCycle: Int
    let averagePeriod: Int
    let today: Date

    static let lutealDays = 14
    static let fertileBefore = 5
    static let fertileAfter = 1
    private static let window = 6
    private static let plausibleCycle = 15...60

    init(periodDays: [Date], defaultPeriod: Int, defaultCycle: Int, today: Date = .now) {
        self.today = DayKey.of(today)
        let periods = Self.spans(from: periodDays)
        self.periods = periods
        let lengths = zip(periods, periods.dropFirst()).map { DayKey.days(from: $0.start, to: $1.start) }
        cycleLengths = lengths
        let recent = Array(lengths.filter { Self.plausibleCycle.contains($0) }.suffix(Self.window))
        averageCycle = Self.mean(recent) ?? defaultCycle
        // A period still running today is not finished, so it does not count towards the average.
        let todayKey = self.today
        let finished: [Int] = periods.filter { $0.end < todayKey }.suffix(Self.window).map(\.length)
        averagePeriod = Self.mean(finished) ?? defaultPeriod
    }

    private static func mean(_ values: [Int]) -> Int? {
        guard !values.isEmpty else { return nil }
        let total = Double(values.reduce(0, +))
        return Int((total / Double(values.count)).rounded())
    }

    /// Groups days into runs of consecutive days.
    static func spans(from days: [Date]) -> [PeriodSpan] {
        let sorted = Set(days.map(DayKey.of)).sorted()
        var spans: [PeriodSpan] = []
        var start: Date?
        var last: Date?
        for day in sorted {
            if let current = last, DayKey.days(from: current, to: day) == 1 {
                last = day
            } else {
                if let start, let last { spans.append(PeriodSpan(start: start, end: last)) }
                start = day
                last = day
            }
        }
        if let start, let last { spans.append(PeriodSpan(start: start, end: last)) }
        return spans
    }

    var hasData: Bool { !periods.isEmpty }

    /// The latest period that started on or before today.
    var lastPeriod: PeriodSpan? { periods.last { $0.start <= today } }

    /// The span running today, if any.
    var currentPeriod: PeriodSpan? { periods.last { $0.contains(today) } }

    /// The next expected start. If it has passed without a logged period, it stays on the late date.
    var expectedStart: Date? {
        guard let lastPeriod else { return nil }
        return DayKey.add(averageCycle, to: lastPeriod.start)
    }

    /// The next start drawn on the calendar: the expected start, or today when late.
    var nextStart: Date? {
        guard let expectedStart else { return nil }
        return max(expectedStart, today)
    }

    var cycleDay: Int? {
        guard let lastPeriod else { return nil }
        return DayKey.days(from: lastPeriod.start, to: today) + 1
    }

    var status: CycleStatus {
        guard let expectedStart else { return .noData }
        if let currentPeriod {
            return .period(day: DayKey.days(from: currentPeriod.start, to: today) + 1)
        }
        let days = DayKey.days(from: today, to: expectedStart)
        if days > 0 { return .upcoming(days: days) }
        if days == 0 { return .dueToday }
        return .late(days: -days)
    }

    /// The ovulation day of the cycle running today (or the next one, once it has passed).
    var nextOvulation: Date? {
        guard let nextStart else { return nil }
        let thisCycle = DayKey.add(-Self.lutealDays, to: nextStart)
        if thisCycle >= today { return thisCycle }
        return DayKey.add(averageCycle - Self.lutealDays, to: nextStart)
    }

    var daysToOvulation: Int? {
        nextOvulation.map { DayKey.days(from: today, to: $0) }
    }

    /// The next fertile window that has not ended yet.
    var nextFertileWindow: ClosedRange<Date>? {
        guard let nextOvulation else { return nil }
        return DayKey.add(-Self.fertileBefore, to: nextOvulation)...DayKey.add(Self.fertileAfter, to: nextOvulation)
    }

    /// Predicted period starts after the last logged one, `count` cycles ahead.
    func predictedStarts(count: Int = 12) -> [Date] {
        guard let nextStart else { return [] }
        return (0..<count).map { DayKey.add($0 * averageCycle, to: nextStart) }
    }

    /// Largest minus smallest of the recent cycle lengths.
    var variation: Int? {
        let recent = cycleLengths.filter { Self.plausibleCycle.contains($0) }.suffix(Self.window)
        guard let low = recent.min(), let high = recent.max(), recent.count > 1 else { return nil }
        return high - low
    }

    /// Everything the calendar needs for one day.
    func info(for date: Date, loggedPeriod: Bool? = nil) -> DayInfo {
        let day = DayKey.of(date)
        var info = DayInfo()
        info.isLoggedPeriod = loggedPeriod ?? periods.contains { $0.contains(day) }

        let actualStarts = periods.map(\.start)
        let predicted = predictedStarts().filter { start in !actualStarts.contains(start) }
        let starts = (actualStarts + predicted).sorted()
        guard let index = starts.lastIndex(where: { $0 <= day }) else { return info }

        let cycleStart = starts[index]
        let cycleLength = index + 1 < starts.count ? DayKey.days(from: cycleStart, to: starts[index + 1]) : averageCycle
        let dayIndex = DayKey.days(from: cycleStart, to: day)
        info.cycleDay = dayIndex + 1

        let isPredictedCycle = !actualStarts.contains(cycleStart)
        info.isPredictedPeriod = !info.isLoggedPeriod && isPredictedCycle && day >= today && dayIndex < averagePeriod

        let ovulationIndex = cycleLength - Self.lutealDays
        info.isOvulation = dayIndex == ovulationIndex
        info.isFertile = (ovulationIndex - Self.fertileBefore...ovulationIndex + Self.fertileAfter).contains(dayIndex)
        if info.isLoggedPeriod || info.isPredictedPeriod {
            info.isFertile = false
            info.isOvulation = false
        }

        if info.isLoggedPeriod || info.isPredictedPeriod {
            info.phase = .period
        } else if info.isOvulation {
            info.phase = .ovulation
        } else if info.isFertile {
            info.phase = .fertile
        } else if dayIndex < ovulationIndex - Self.fertileBefore {
            info.phase = .follicular
        } else {
            info.phase = .luteal
        }

        if info.isOvulation || abs(dayIndex - ovulationIndex) == 1 {
            info.chance = .high
        } else if info.isFertile {
            info.chance = .medium
        }
        return info
    }

    /// Pregnancy dating from the first day of the last period: week and day, and the due date
    /// 280 days on.
    var pregnancy: (week: Int, day: Int, due: Date)? {
        guard let lastPeriod else { return nil }
        let days = DayKey.days(from: lastPeriod.start, to: today)
        guard days >= 0 else { return nil }
        return (days / 7, days % 7, DayKey.add(280, to: lastPeriod.start))
    }
}
