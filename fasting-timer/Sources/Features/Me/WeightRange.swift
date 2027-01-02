import Foundation

/// The weight chart's time range. Month and All are PRO.
enum WeightRange: String, CaseIterable, Identifiable {
    case week, month, all

    var id: String { rawValue }
    var title: String {
        switch self {
        case .week: "Week"
        case .month: "Month"
        case .all: "All"
        }
    }
    var isFree: Bool { self == .week }

    func start(from now: Date) -> Date? {
        switch self {
        case .week: now.addingTimeInterval(-7 * 24 * 3600)
        case .month: now.addingTimeInterval(-30 * 24 * 3600)
        case .all: nil
        }
    }
}
