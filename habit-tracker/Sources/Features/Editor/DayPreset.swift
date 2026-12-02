import Foundation

/// A one-tap set of repeat days.
struct DayPreset: Identifiable {
    let label: String
    let days: Set<Int>

    var id: String { label }

    static let all = [
        DayPreset(label: "Every day", days: Weekdays.everyDay),
        DayPreset(label: "Weekdays", days: Weekdays.workdays),
        DayPreset(label: "Weekends", days: Weekdays.weekends),
    ]
}
