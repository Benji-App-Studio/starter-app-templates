import Foundation

/// The five tabs, in the reference app's order.
enum AppTab: Hashable, CaseIterable {
    case home, journal, tests, growth, profile

    var title: String {
        switch self {
        case .home: "Home"
        case .journal: "Journal"
        case .tests: "Tests"
        case .growth: "Growth"
        case .profile: "Profile"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .journal: "book.closed.fill"
        case .tests: "square.grid.2x2.fill"
        case .growth: "leaf.fill"
        case .profile: "person.crop.square.fill"
        }
    }
}
