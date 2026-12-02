import Foundation

/// Cravings logged on one day, for the week chart.
struct DayCount: Identifiable {
    let day: Date
    let count: Int
    let isToday: Bool

    var id: Date { day }
}
