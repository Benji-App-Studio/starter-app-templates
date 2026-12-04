import Foundation

enum HistoryRange: String, CaseIterable, Identifiable {
    case week, month, year

    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    var days: Int {
        switch self {
        case .week: 7
        case .month: 30
        case .year: 365
        }
    }
}
