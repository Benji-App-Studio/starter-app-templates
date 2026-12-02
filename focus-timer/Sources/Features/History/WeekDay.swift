import Foundation

/// One bar of the week chart.
struct WeekDay: Identifiable {
    let date: Date
    let minutes: Int
    let isToday: Bool
    var id: Date { date }
}
