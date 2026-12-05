import Foundation

/// Works out which awards are earned, when, and how close the rest are, from the cached days.
/// Awards use today's goal for every day, so changing the goal re-scores history.
enum AwardBook {
    static func statuses(index: ActivityIndex, goal: Int, calendar: Calendar, today: Date = .now) -> [AwardStatus] {
        AwardCatalog.all.map { status(for: $0, index: index, goal: goal, calendar: calendar, today: today) }
    }

    static func status(for award: Award, index: ActivityIndex, goal: Int, calendar: Calendar, today: Date) -> AwardStatus {
        let days = index.days
        switch award.rule {
        case .goalDays(let count):
            let hits = days.filter { $0.steps >= goal }
            let earned = hits.count >= count ? hits[count - 1].day : nil
            return AwardStatus(award: award, earnedOn: earned, progress: fraction(hits.count, of: count), history: [])
        case .goalPercent(let percent):
            let target = goal * percent / 100
            let hits = days.filter { $0.steps >= target }.map(\.day)
            let best = days.map(\.steps).max() ?? 0
            return AwardStatus(award: award, earnedOn: hits.first, progress: fraction(best, of: target), history: hits.reversed())
        case .daySteps(let target):
            let hits = days.filter { $0.steps >= target }.map(\.day)
            let best = days.map(\.steps).max() ?? 0
            return AwardStatus(award: award, earnedOn: hits.first, progress: fraction(best, of: target), history: hits.reversed())
        case .streak(let length):
            var run = 0
            var best = 0
            var earned: Date?
            var previous: Date?
            for day in days {
                let follows = previous.map { DateMath.addDays(1, to: $0) == day.day } ?? false
                run = day.steps >= goal ? (follows ? run + 1 : 1) : 0
                best = max(best, run)
                if earned == nil && run >= length { earned = day.day }
                previous = day.day
            }
            return AwardStatus(award: award, earnedOn: earned, progress: fraction(best, of: length), history: [])
        case .lifetime(let target):
            var total = 0
            var earned: Date?
            for day in days {
                total += day.steps
                if earned == nil && total >= target { earned = day.day }
            }
            return AwardStatus(award: award, earnedOn: earned, progress: fraction(total, of: target), history: [])
        case .perfectWeek:
            let weeks = perfectWeeks(index: index, goal: goal, calendar: calendar, today: today)
            let bestWeek = bestWeekHits(index: index, goal: goal, calendar: calendar)
            return AwardStatus(award: award, earnedOn: weeks.first, progress: fraction(bestWeek, of: 7), history: weeks.reversed())
        }
    }

    private static func perfectWeeks(index: ActivityIndex, goal: Int, calendar: Calendar, today: Date) -> [Date] {
        guard let first = index.days.first?.day,
              var week = calendar.dateInterval(of: .weekOfYear, for: first)?.start else { return [] }
        var result: [Date] = []
        while let end = calendar.date(byAdding: .day, value: 7, to: week), end <= DateMath.addDays(1, to: DateMath.startOfDay(today)) {
            let allHit = DateMath.days(from: week, to: end).allSatisfy { index.steps(on: $0) >= goal }
            if allHit { result.append(week) }
            week = end
        }
        return result
    }

    private static func bestWeekHits(index: ActivityIndex, goal: Int, calendar: Calendar) -> Int {
        var counts: [Date: Int] = [:]
        for day in index.days where day.steps >= goal {
            guard let week = calendar.dateInterval(of: .weekOfYear, for: day.day)?.start else { continue }
            counts[week, default: 0] += 1
        }
        return counts.values.max() ?? 0
    }

    private static func fraction(_ value: Int, of target: Int) -> Double {
        target > 0 ? min(1, Double(value) / Double(target)) : 0
    }
}
