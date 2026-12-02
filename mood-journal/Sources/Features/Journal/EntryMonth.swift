import Foundation

/// One month of written days in the Journal list, newest first, with how many days of each mood.
struct EntryMonth: Identifiable {
    /// `yyyy-MM`.
    let id: String
    let entries: [CheckIn]

    var counts: [Mood: Int] {
        Dictionary(grouping: entries, by: \.mood).mapValues(\.count)
    }

    /// Splits entries (already newest first) into months, keeping that order.
    static func group(_ entries: [CheckIn]) -> [EntryMonth] {
        var months: [EntryMonth] = []
        for entry in entries {
            let month = String(entry.day.prefix(7))
            if let last = months.last, last.id == month {
                months[months.count - 1] = EntryMonth(id: month, entries: last.entries + [entry])
            } else {
                months.append(EntryMonth(id: month, entries: [entry]))
            }
        }
        return months
    }
}
