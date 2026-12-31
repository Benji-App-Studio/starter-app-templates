import Foundation

/// The tabs, in the order of the tab bar.
nonisolated enum AppTab: Int, CaseIterable, Identifiable {
    case home, library, settings

    var id: Self { self }

    var title: String {
        switch self {
        case .home: "Home"
        case .library: "Library"
        case .settings: "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .home: "rectangle.stack.fill"
        case .library: "books.vertical.fill"
        case .settings: "gearshape.fill"
        }
    }
}
