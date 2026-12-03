import Foundation

/// Week or Month on the Moods chart.
enum MoodChartRange: String, CaseIterable, Identifiable {
    case week, month

    var id: String { rawValue }
    var title: String { self == .week ? "Week" : "Month" }
    var days: Int { self == .week ? 7 : 30 }
}
