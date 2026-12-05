import Foundation

struct ActivityTotals: Hashable {
    var steps = 0
    var distance: Double = 0
    var floors = 0
    var minutes = 0
    /// Days in the range that had any steps.
    var activeDays = 0

    mutating func add(_ day: DayActivity) {
        steps += day.steps
        distance += day.distance
        floors += day.floors
        minutes += day.activeMinutes
        if day.steps > 0 { activeDays += 1 }
    }
}
