import Foundation

/// One bar of the two-week chart. Zero calories when nothing was logged.
struct ChartDay: Identifiable {
    let day: Int
    let calories: Int

    var id: Int { day }
}
