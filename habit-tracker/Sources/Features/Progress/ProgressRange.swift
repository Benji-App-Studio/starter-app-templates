import Foundation

/// How far back Progress looks. Month and Year are Pro.
enum ProgressRange: String, CaseIterable, Identifiable {
    case week, month, year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .week: "Week"
        case .month: "Month"
        case .year: "Year"
        }
    }

    /// What the price page names when this range is locked.
    var feature: ProFeature? {
        switch self {
        case .week: nil
        case .month: .monthReport
        case .year: .yearReport
        }
    }
}
