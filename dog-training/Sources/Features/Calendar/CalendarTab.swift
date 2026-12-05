import Foundation

enum CalendarTab: String, CaseIterable, Identifiable {
    case events, health

    var id: String { rawValue }

    var title: String {
        switch self {
        case .events: "My events"
        case .health: "Health check"
        }
    }
}
