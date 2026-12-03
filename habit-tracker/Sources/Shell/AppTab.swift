import Foundation

/// The five tabs. The bar shows icons only; the mood smiley floats above it at the bottom right.
enum AppTab: String, CaseIterable, Identifiable {
    case home, stats, group, report, me

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .stats: "Stats"
        case .group: "Group"
        case .report: "Report"
        case .me: "Me"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .stats: "list.bullet.rectangle.portrait.fill"
        case .group: "person.2.fill"
        case .report: "list.clipboard.fill"
        case .me: "gearshape.fill"
        }
    }
}
