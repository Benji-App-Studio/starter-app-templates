import Foundation

/// One day of the week chart: its total and each session's length, in the order they ended.
struct WeekDay: Identifiable {
    let date: Date
    let minutes: Int
    let lengths: [Int]
    let isToday: Bool
    var id: Date { date }
}
