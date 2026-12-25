import Foundation
import SwiftData

/// One calendar day of the Diary, newest entry first.
struct DiaryDay: Identifiable {
    let day: Date
    let entries: [DiaryEntry]

    var id: Date { day }
}

/// Turns every logged row into timeline entries and groups them by day.
enum DiaryFeed {
    /// Newest first. The first-day entry is always last: it takes the join date, or the oldest
    /// entry's time when sample data reaches further back than that.
    static func entries(checkIns: [CheckIn], cravings: [CravingLog], slips: [Slip], memories: [Memory],
                        challenges: [Challenge], trophies: [TrophyUnlock], breaths: [BreathSession],
                        posts: [CirclePost], joinedAt: Date, currencyCode: String) -> [DiaryEntry] {
        func entry(_ prefix: String, _ model: any PersistentModel, _ date: Date, _ source: DiaryEntry.Source) -> DiaryEntry {
            DiaryEntry(id: "\(prefix)\(model.persistentModelID.hashValue)", date: date, source: source, currencyCode: currencyCode)
        }
        var list: [DiaryEntry] = []
        list += checkIns.map { entry("c", $0, $0.date, .checkIn($0)) }
        list += cravings.map { entry("k", $0, $0.date, .craving($0)) }
        list += slips.map { entry("s", $0, $0.date, .slip($0)) }
        list += memories.map { entry("m", $0, $0.date, .memory($0)) }
        list += challenges.map { entry("h", $0, $0.createdAt, .challenge($0)) }
        list += breaths.map { entry("b", $0, $0.date, .breath($0)) }
        list += posts.map { entry("p", $0, $0.date, .post($0)) }
        list += trophies.compactMap { unlock in
            unlock.trophy.map { DiaryEntry(id: "t\(unlock.trophyID)", date: unlock.date, source: .trophy($0), currencyCode: currencyCode) }
        }
        list.sort { $0.date > $1.date }
        let firstDay = min(joinedAt, list.last?.date ?? joinedAt)
        list.append(DiaryEntry(id: "first-day", date: firstDay, source: .firstDay, currencyCode: currencyCode))
        return list
    }

    static func days(_ entries: [DiaryEntry], calendar: Calendar = .current) -> [DiaryDay] {
        var days: [DiaryDay] = []
        var current: [DiaryEntry] = []
        var currentDay: Date?
        for entry in entries {
            let day = calendar.startOfDay(for: entry.date)
            if day != currentDay, let open = currentDay {
                days.append(DiaryDay(day: open, entries: current))
                current = []
            }
            currentDay = day
            current.append(entry)
        }
        if let open = currentDay {
            days.append(DiaryDay(day: open, entries: current))
        }
        return days
    }

    /// "Today", "Yesterday", then the weekday and date; the year only when it is not this one.
    static func title(for day: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        if calendar.isDate(day, inSameDayAs: now) { return "Today" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(day, inSameDayAs: yesterday) {
            return "Yesterday"
        }
        let style = Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide)
        return day.formatted(calendar.isDate(day, equalTo: now, toGranularity: .year) ? style : style.year())
    }
}
