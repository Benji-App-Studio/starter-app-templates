import Foundation

/// The four destinations around the + button.
enum MainTab: String, CaseIterable, Identifiable {
    case profile, diary, circle, explore

    var id: String { rawValue }

    var title: String {
        switch self {
        case .profile: "Progress"
        case .diary: "Diary"
        case .circle: "Circle"
        case .explore: "Explore"
        }
    }

    var symbol: String {
        switch self {
        case .profile: "chart.line.uptrend.xyaxis"
        case .diary: "book.closed"
        case .circle: "person.2"
        case .explore: "safari"
        }
    }
}
