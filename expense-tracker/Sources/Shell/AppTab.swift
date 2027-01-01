import Foundation

/// The four tabs. The + between them opens a new entry.
enum AppTab: Int, CaseIterable, Identifiable {
    case envelopes, activity, insights, accounts

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .envelopes: "Envelopes"
        case .activity: "Activity"
        case .insights: "Insights"
        case .accounts: "Accounts"
        }
    }

    var symbol: String {
        switch self {
        case .envelopes: "envelope.open"
        case .activity: "list.bullet"
        case .insights: "chart.bar"
        case .accounts: "building.columns"
        }
    }
}
