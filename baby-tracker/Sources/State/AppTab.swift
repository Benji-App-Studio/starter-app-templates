import Foundation

enum AppTab: Int, CaseIterable, Identifiable {
    case activity, history, trends, guides, account

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .activity: "Activity"
        case .history: "History"
        case .trends: "Trends"
        case .guides: "Guides"
        case .account: "Account"
        }
    }

    var symbol: String {
        switch self {
        case .activity: "sun.horizon"
        case .history: "calendar"
        case .trends: "chart.bar"
        case .guides: "book"
        case .account: "person"
        }
    }

    /// Activity, History and Trends belong to one profile; the header names it there.
    var followsProfile: Bool { self != .guides && self != .account }
}
