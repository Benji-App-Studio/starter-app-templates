import Foundation

/// The written days and what follows from them, worked out one time for each change and handed to the pages.
struct Diary {
    let book: CycleBook
    let logs: [Day: DayLog]

    init(_ logs: [DayLog], model: AppModel, today: Day) {
        self.logs = Dictionary(logs.map { ($0.date, $0) }) { first, _ in first }
        book = CycleBook(model.cycleInput(periodDays: logs.filter(\.isPeriod).map(\.date), today: today))
    }

    var today: Day { book.today }

    /// The number of a day in its cycle. While a period is late, its days still belong to the cycle that runs.
    func number(of day: Day) -> Int? {
        if day <= today, let start = book.current?.start, day >= start { return day - start + 1 }
        return book.info(for: day).cycleDay
    }

    /// So soon after the last start it is bleeding in between, not a new period.
    var canStartPeriod: Bool { !book.input.isPregnant && !book.isOnPeriod && !asksIfStillOn && (book.cycleDay ?? .max) > CycleBook.shortest }

    /// A period was started with the button, its usual days are over, and nobody said whether it goes on.
    var asksIfStillOn: Bool {
        guard let start = book.input.runningStart, let current = book.current, current.start == start, !book.input.isPregnant else { return false }
        return !current.bleeding.contains(today) && today - current.periodEnd <= 3
    }

    // MARK: The flower

    func petals() -> [Petal] {
        if book.input.isPregnant { return Array(repeating: Petal(), count: 40) }
        guard let current = book.current else { return Array(repeating: Petal(), count: book.input.usualCycle) }
        return petals(from: current.start, count: book.averageCycle)
    }

    func petals(of cycle: CycleBook.Cycle) -> [Petal] { petals(from: cycle.start, count: min(CycleBook.longest, cycle.length ?? book.averageCycle)) }

    private func petals(from start: Day, count: Int) -> [Petal] {
        let info = book.info(for: start...(start + (count - 1)))
        return (0..<count).map { offset in
            let day = start + offset
            let kind: Petal.Kind = switch info[day]?.phase {
            case .period: .rose
            case .fertile: .gold
            case .bloom: .bloom
            default: .plain
            }
            return Petal(kind: kind, hasDew: day <= today && logs[day]?.hasDetails == true)
        }
    }

    /// How many petals are open today.
    var open: Double {
        switch book.status {
        case .noDates: 0
        case .pregnant(let week, let day, _): min(40, Double(week) + Double(day) / 7)
        default: Double(min(book.averageCycle, book.cycleDay ?? 0))
        }
    }

    // MARK: What was there before

    struct Habit: Identifiable, Hashable {
        let symptom: Symptom
        /// In how many of the last cycles it came on these days.
        let times: Int
        let of: Int
        var id: String { symptom.id }
    }

    /// What was written near this day of the cycle in earlier cycles: counted from the start, and before a period from its end.
    func habits(around day: Day) -> [Habit] {
        let past = book.finished.suffix(6)
        guard past.count > 1, let number = book.cycleDay.map({ $0 + (day - today) }), number > 0 else { return [] }
        let left = book.averageCycle - number, countsBack = left < 8
        var times: [String: Int] = [:]
        for cycle in past {
            guard let length = cycle.length else { continue }
            let center = countsBack ? cycle.start + (length - 1 - left) : cycle.start + (number - 1)
            var seen: Set<String> = []
            for near in (center - 1)...(center + 1) { logs[near]?.symptoms.forEach { seen.insert($0.id) } }
            seen.forEach { times[$0, default: 0] += 1 }
        }
        return times.compactMap { id, count in
            guard count > 1, let symptom = CycleConfig.symptom(id) else { return nil }
            return Habit(symptom: symptom, times: count, of: past.count)
        }
        .sorted { ($0.times, $1.symptom.title) > ($1.times, $0.symptom.title) }
    }

    /// How often each symptom was written in the last cycles, most often first.
    func oftenSymptoms(since first: Day) -> [(symptom: Symptom, days: Int)] {
        var days: [String: Int] = [:]
        for (day, log) in logs where day >= first && day <= today { log.symptoms.forEach { days[$0.id, default: 0] += 1 } }
        return days.compactMap { id, count in CycleConfig.symptom(id).map { ($0, count) } }.sorted { ($0.days, $1.symptom.title) > ($1.days, $0.symptom.title) }
    }

    /// The symptoms of one cycle, for its page.
    func symptoms(in cycle: CycleBook.Cycle) -> [(symptom: Symptom, days: Int)] {
        var days: [String: Int] = [:]
        let end = cycle.end ?? today
        for (day, log) in logs where day >= cycle.start && day <= end { log.symptoms.forEach { days[$0.id, default: 0] += 1 } }
        return days.compactMap { id, count in CycleConfig.symptom(id).map { ($0, count) } }.sorted { ($0.days, $1.symptom.title) > ($1.days, $0.symptom.title) }
    }
}
