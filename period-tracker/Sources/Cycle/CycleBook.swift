import Foundation

/// What the logged period days say, and what is likely to come. Pure: days in, answers out. It is the only place where
/// anything is predicted, and every prediction is an estimate.
nonisolated struct CycleBook: Sendable {
    struct Input: Equatable, Sendable {
        /// Logged period days. Days after today do not count: nobody has lived them yet.
        var periodDays: [Day] = []
        /// What the person said about themself. Used until the app has seen enough.
        var usualPeriod = 5
        var usualCycle = 28
        var isIrregular = false
        /// False with hormones, under 16, or when switched off.
        var showsFertile = true
        var isPregnant = false
        /// Cycles up to 45 days are usual in the first years.
        var isTeen = false
        /// First day of a period that is running, started with the button.
        var runningStart: Day?
        var today: Day
    }

    /// From the first day of one period to the day before the next.
    struct Cycle: Hashable, Identifiable, Sendable {
        let start: Day
        /// Nil while it is running.
        let length: Int?
        let periodEnd: Day
        /// Days with bleeding, without a day left out in the middle.
        let bleeding: [Day]
        var id: Int { start.number }
        var periodLength: Int { periodEnd - start + 1 }
        var end: Day? { length.map { start + ($0 - 1) } }
    }

    /// Two starts nearer than this are one cycle with bleeding in between.
    static let shortest = 15
    static let longest = 60
    static let lutealDays = 14
    static let fertileBefore = 5
    static let fertileAfter = 1
    private static let window = 6

    let input: Input
    /// Oldest first. The last one is running.
    let cycles: [Cycle]
    let averageCycle: Int
    let averagePeriod: Int
    /// Recent full cycles that count for the average.
    let recentLengths: [Int]

    var today: Day { input.today }
    var current: Cycle? { cycles.last }
    var finished: [Cycle] { Array(cycles.dropLast()) }

    init(_ input: Input) {
        self.input = input
        let days = Set(input.periodDays.filter { $0 <= input.today }).sorted()
        // Runs of bleeding. One day left out does not end a period.
        var runs: [[Day]] = []
        for day in days {
            if let last = runs.last?.last, day - last <= 2 { runs[runs.count - 1].append(day) } else { runs.append([day]) }
        }
        // A run that starts too soon after the last period belongs to that cycle.
        var starts: [[Day]] = []
        for run in runs {
            if let last = starts.last?.first, run[0] - last < Self.shortest { continue }
            starts.append(run)
        }
        cycles = starts.enumerated().map { index, run in
            Cycle(start: run[0], length: index + 1 < starts.count ? starts[index + 1][0] - run[0] : nil, periodEnd: run[run.count - 1], bleeding: run)
        }
        let lengths = cycles.compactMap(\.length).filter { $0 <= Self.longest }
        recentLengths = Array(lengths.suffix(Self.window))
        averageCycle = min(Self.longest, max(Self.shortest, Self.mean(recentLengths) ?? input.usualCycle))
        // A period that may still go on says nothing about how long periods are.
        let ended = cycles.filter { $0.periodEnd < input.today && $0.start != input.runningStart }.suffix(Self.window).map(\.periodLength)
        averagePeriod = min(14, max(1, Self.mean(Array(ended)) ?? input.usualPeriod))
    }

    private static func mean(_ values: [Int]) -> Int? {
        values.isEmpty ? nil : Int((Double(values.reduce(0, +)) / Double(values.count)).rounded())
    }

    // MARK: Now

    enum Status: Equatable, Sendable {
        case noDates
        /// Day 1, 2, 3 … of a period.
        case period(day: Int)
        case waiting(days: Int)
        case dueToday
        case late(days: Int)
        case pregnant(week: Int, day: Int, due: Day)
    }

    /// The day of the running cycle, 1 on the first day.
    var cycleDay: Int? { current.map { today - $0.start + 1 } }
    var isOnPeriod: Bool { current.map { $0.bleeding.contains(today) } ?? false }
    var expectedStart: Day? { input.isPregnant ? nil : current.map { $0.start + averageCycle } }

    var status: Status {
        guard let current else { return .noDates }
        if input.isPregnant {
            let days = today - current.start
            return .pregnant(week: days / 7, day: days % 7, due: current.start + 280)
        }
        if isOnPeriod { return .period(day: today - current.start + 1) }
        let days = current.start + averageCycle - today
        return days > 0 ? .waiting(days: days) : days == 0 ? .dueToday : .late(days: -days)
    }

    /// How far the next start can lie from the expected day, each way.
    var margin: Int {
        if let low = recentLengths.min(), let high = recentLengths.max(), recentLengths.count > 2 { return min(7, max(1, (high - low + 1) / 2)) }
        return input.isIrregular ? 4 : 2
    }

    /// The days on which the next period is likely to start, never in the past.
    var expectedRange: ClosedRange<Day>? {
        guard let expectedStart, expectedStart >= today else { return nil }
        return max(today, expectedStart - margin)...(expectedStart + margin)
    }

    var variation: Int? {
        guard recentLengths.count > 1, let low = recentLengths.min(), let high = recentLengths.max() else { return nil }
        return high - low
    }

    /// The fertile window that is open today or comes next.
    var fertileWindow: ClosedRange<Day>? {
        guard input.showsFertile, let bloomDay else { return nil }
        return (bloomDay - Self.fertileBefore)...(bloomDay + Self.fertileAfter)
    }

    /// The next likely day of ovulation: in this cycle, or in the one after when its window has closed.
    var bloomDay: Day? {
        guard input.showsFertile, let expectedStart else { return nil }
        let next = max(expectedStart, today), here = next - Self.lutealDays
        return here + Self.fertileAfter >= today ? here : here + averageCycle
    }

    // MARK: Any day

    enum Phase: String, Sendable { case period, before, fertile, bloom, after }

    struct Info: Equatable, Sendable {
        /// 1 on the first day of its cycle. Nil before the first one.
        var cycleDay: Int?
        var phase: Phase?
        var isBleeding = false
        /// Bleeding is likely, not logged.
        var isExpectedPeriod = false
    }

    /// Starts after the last logged one. None while pregnant.
    func comingStarts(until last: Day) -> [Day] {
        guard let expectedStart else { return [] }
        var starts: [Day] = [], next = max(expectedStart, today)
        // A late period can start today; while it has not, the days from today on are only likely.
        while next <= last, starts.count < 40 { starts.append(next); next = next + averageCycle }
        return starts
    }

    /// Everything a calendar needs for a run of days, worked out once.
    func info(for range: ClosedRange<Day>) -> [Day: Info] {
        let logged = Set(input.periodDays.filter { $0 <= today })
        let real = cycles.map(\.start), coming = comingStarts(until: range.upperBound), starts = real + coming
        var result: [Day: Info] = [:], index = -1
        for day in range.lowerBound...range.upperBound {
            while index + 1 < starts.count, starts[index + 1] <= day { index += 1 }
            var info = Info(isBleeding: logged.contains(day))
            if index >= 0 {
                let start = starts[index], isComing = index >= real.count, number = day - start + 1
                // The running cycle keeps its usual length when the period is late, or its past would change each day.
                let length = index + 1 < real.count ? starts[index + 1] - start : averageCycle
                if !input.isPregnant || day <= today { info.cycleDay = number }
                info.isExpectedPeriod = isComing && !info.isBleeding && number <= averagePeriod
                let isPeriod = info.isBleeding || info.isExpectedPeriod || (!isComing && number <= cycles[index].periodLength)
                info.phase = input.isPregnant && day >= (current?.start ?? day) ? nil : phase(number: number, length: length, isPeriod: isPeriod)
            }
            result[day] = info
        }
        return result
    }

    func info(for day: Day) -> Info { info(for: day...day)[day] ?? Info() }

    func phase(number: Int, length: Int, isPeriod: Bool) -> Phase {
        if isPeriod { return .period }
        let bloom = length - Self.lutealDays + 1
        guard input.showsFertile else { return number < bloom ? .before : .after }
        if number == bloom { return .bloom }
        if (bloom - Self.fertileBefore...bloom + Self.fertileAfter).contains(number) { return .fertile }
        return number < bloom ? .before : .after
    }

    // MARK: Worth a word with a doctor

    enum Note: Equatable, Sendable { case shortCycles, longCycles, longPeriod(days: Int), noPeriod(days: Int) }

    var note: Note? {
        guard !input.isPregnant else { return nil }
        if let current, input.showsFertile || input.isTeen, today - current.start >= 90 { return .noPeriod(days: today - current.start) }
        if let length = cycles.suffix(2).map(\.periodLength).max(), length > 8 { return .longPeriod(days: length) }
        let last = recentLengths.suffix(3), high = input.isTeen ? 45 : 35
        if last.filter({ $0 < 21 }).count > 1 { return .shortCycles }
        if last.filter({ $0 > high }).count > 1 { return .longCycles }
        return nil
    }
}
