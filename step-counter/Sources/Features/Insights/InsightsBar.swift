import Foundation

/// One bar of the Insights chart.
struct InsightsBar: Identifiable, Hashable {
    let start: Date
    let value: Double
    var id: Date { start }
}
