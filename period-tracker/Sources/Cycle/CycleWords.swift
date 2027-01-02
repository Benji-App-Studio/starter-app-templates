import Foundation

/// Everything the app says about a day or a cycle. Predictions are always "likely".
struct CycleWords {
    let title: String
    let text: String

    /// What the flower says today.
    static func today(_ diary: Diary, goal: Goal, isChild: Bool = false) -> CycleWords {
        let book = diary.book
        if diary.asksIfStillOn { return CycleWords(title: "Is your period still on?", text: "Day \(book.cycleDay ?? 1). Yours are usually \(book.averagePeriod.days) long.") }
        switch book.status {
        case .noDates:
            return CycleWords(title: "Your flower waits for its first date", text: "Mark your last period and it starts to grow.")
        case .period(let day):
            return CycleWords(title: "Day \(day) of your period", text: day < book.averagePeriod ? "Usually \(book.averagePeriod.days). About \((book.averagePeriod - day).days) to go." : "Usually \(book.averagePeriod.days).")
        case .pregnant(let week, let day, let due):
            if week > 42 { return CycleWords(title: week.weeks, text: "Counted from your last period. If that no longer fits, change what the app is for in Me.") }
            return CycleWords(title: week == 0 ? (day + 1).days : day == 0 ? week.weeks : "\(week.weeks) and \(day.days)", text: "Counted from your last period. Due around \(due.long).")
        case .late(let days):
            let isBaby = goal == .conceive
            return CycleWords(title: "\(days.days) later than expected", text: days > 40 ? "It can have many reasons. A doctor can find out which." : isChild ? "In the first years that happens often." : isBaby ? "A home test can tell you now." : "That happens. If you could be pregnant, a home test can tell you now.")
        case .dueToday:
            return CycleWords(title: "Your period can start today", text: "Day \(book.cycleDay ?? 1). Give or take \(book.margin.days).")
        case .waiting(let days):
            if goal == .conceive, let window = book.fertileWindow, let bloom = book.bloomDay, window.lowerBound - book.today < days {
                if book.today == bloom { return CycleWords(title: "Full bloom: likely ovulation today", text: "Your fertile days likely end on \(window.upperBound.long).") }
                if window.contains(book.today) { return CycleWords(title: "Likely one of your fertile days", text: book.today < bloom ? "Likely ovulation in \((bloom - book.today).days)." : "The last one of this cycle.") }
                if window.lowerBound > book.today { return CycleWords(title: "Fertile days likely in \((window.lowerBound - book.today).days)", text: "From \(Day.span(window)). Likely ovulation on \(bloom.long).") }
            }
            return CycleWords(title: days == 1 ? "Period likely tomorrow" : "Period likely in \(days.days)", text: "Day \(book.cycleDay ?? 1). Expected \(book.expectedRange.map(Day.span) ?? "").")
        }
    }

    /// What a chosen day is.
    static func day(_ day: Day, _ diary: Diary) -> CycleWords {
        let info = diary.book.info(for: day), log = diary.logs[day]
        var parts: [String] = []
        if let phase = name(info, log) { parts.append(phase) }
        if !info.isBleeding, let flow = log?.flow, flow > 0 { parts.append("Bleeding, \(CycleConfig.title(of: "\(flow)", in: CycleConfig.flows).lowercased())") }
        if day <= diary.today, let log, log.hasDetails { parts.append(summary(log)) }
        if parts.isEmpty { parts.append(day > diary.today ? "Nothing expected." : "Nothing written.") }
        let number = diary.number(of: day).map { "Day \($0)" }
        return CycleWords(title: day == diary.today ? "Today" : day.named, text: ([number].compactMap(\.self) + parts).joined(separator: ". ").replacing("..", with: "."))
    }

    static func name(_ info: CycleBook.Info, _ log: DayLog?) -> String? {
        if info.isBleeding {
            guard let flow = log?.flow, flow > 0 else { return "Period" }
            return "Period, \(CycleConfig.title(of: "\(flow)", in: CycleConfig.flows).lowercased())"
        }
        if info.isExpectedPeriod { return "Period likely" }
        return switch info.phase {
        case .fertile: "Likely fertile"
        case .bloom: "Likely ovulation"
        case .period: "Period, nothing written"
        default: nil
        }
    }

    /// "Cramps, Happy"
    static func summary(_ log: DayLog) -> String {
        var words = log.symptoms.sorted { $0.level > $1.level }.compactMap { CycleConfig.symptom($0.id)?.title }
        words += log.moods.map { CycleConfig.title(of: $0, in: CycleConfig.moods) }
        if words.isEmpty, log.waterGlasses > 0 { words.append("Water, \(log.waterGlasses == 1 ? "1 glass" : "\(log.waterGlasses) glasses")") }
        if words.isEmpty, !log.workouts.isEmpty { words.append("A routine") }
        if words.isEmpty, log.weightKg != nil || log.temperatureC != nil { words.append("Measured") }
        if words.isEmpty, !log.note.isEmpty { words.append("A note") }
        if words.isEmpty, !log.sexLife.isEmpty { words.append("Written") }
        let shown = words.prefix(3).joined(separator: ", ")
        return words.count > 3 ? "\(shown) and \(words.count - 3) more" : shown
    }

    static func note(_ note: CycleBook.Note) -> String {
        switch note {
        case .shortCycles: "More than one of your last cycles was shorter than 21 days. That is worth a word with a doctor."
        case .longCycles: "More than one of your last cycles was longer than usual. Often it is nothing, and a doctor can check it."
        case .longPeriod(let days): "One of your last periods was \(days.days) long. More than 8 days is worth a word with a doctor."
        case .noPeriod(let days): "Your last period began \(days.days) ago. After three months a doctor should look at why."
        }
    }

    /// One sentence about the rhythm.
    static func rhythm(_ book: CycleBook) -> String {
        guard !book.cycles.isEmpty else { return "Mark a period, and your first flower starts to grow." }
        guard book.recentLengths.count > 1, let variation = book.variation else { return "After two full cycles you can see your own rhythm here." }
        if variation <= 7 { return variation == 0 ? "Your last cycles were equally long." : "Between your shortest and your longest cycle \(variation == 1 ? "is" : "are") \(variation.days). That is a steady rhythm." }
        return "Your shortest and longest cycle are \(variation.days) apart, so dates are less sure. Stress, travel and little sleep can do that."
    }
}
