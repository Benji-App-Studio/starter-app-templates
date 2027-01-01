import Foundation

/// Checks a challenge day by day against the drinks in the book.
enum ChallengeJudge {
    static func state(challenge: Challenge, start: String, today: String, book: DayBook) -> ChallengeState {
        let last = DayKey.adding(ChallengeCatalog.days - 1, to: start)
        var day = start
        while day <= last {
            let kept = isKept(day, challenge: challenge, today: today, book: book)
            if day >= today {
                if kept, day == last { return .finished }
                return .running(day: number(of: day, from: start), todayDone: kept)
            }
            if !kept { return .missed(day: day) }
            day = DayKey.adding(1, to: day)
        }
        return .finished
    }

    /// A day counts when its glass was full and the rule was kept.
    static func isKept(_ day: String, challenge: Challenge, today: String, book: DayBook) -> Bool {
        let intake = book.day(day, today: today)
        return intake.isComplete && challenge.rule.isKept(by: intake.drinks)
    }

    private static func number(of day: String, from start: String) -> Int {
        let days = Calendar.current.dateComponents([.day], from: DayKey.date(for: start), to: DayKey.date(for: day)).day ?? 0
        return days + 1
    }
}
