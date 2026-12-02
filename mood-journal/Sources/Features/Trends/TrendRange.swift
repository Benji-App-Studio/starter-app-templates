import Foundation

enum TrendRange: String, CaseIterable, Identifiable {
    case week, month, quarter

    var id: String { rawValue }

    var days: Int {
        switch self {
        case .week: 7
        case .month: 30
        case .quarter: 90
        }
    }

    var label: String { "\(days) days" }
}
