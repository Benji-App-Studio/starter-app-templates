import Foundation

/// The four tabs.
enum AppTab: Int, CaseIterable, Identifiable {
    case today, wall, progress, you

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .today: "Today"
        case .wall: "Wall"
        case .progress: "Progress"
        case .you: "You"
        }
    }

    var symbol: String {
        switch self {
        case .today: "square.grid.2x2.fill"
        case .wall: "photo.fill"
        case .progress: "circle.grid.3x3.fill"
        case .you: "person.fill"
        }
    }
}
