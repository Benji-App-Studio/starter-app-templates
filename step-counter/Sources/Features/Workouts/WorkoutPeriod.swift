import Foundation

enum WorkoutPeriod: String, CaseIterable, Identifiable {
    case week, month, year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .week: "W"
        case .month: "M"
        case .year: "Y"
        }
    }

    var component: Calendar.Component {
        switch self {
        case .week: .weekOfYear
        case .month: .month
        case .year: .year
        }
    }

    /// How the chart buckets workouts inside the period.
    var bucket: Calendar.Component {
        self == .year ? .month : .day
    }
}
