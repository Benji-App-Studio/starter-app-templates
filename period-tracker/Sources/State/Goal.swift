import Foundation

/// What the app is for. It changes what the flower talks about.
enum Goal: String, CaseIterable, Identifiable, Sendable {
    case trackPeriod, conceive, pregnancy

    var id: String { rawValue }
    var title: String {
        switch self {
        case .trackPeriod: "My period"
        case .conceive: "To have a baby"
        case .pregnancy: "My pregnancy"
        }
    }
    var note: String {
        switch self {
        case .trackPeriod: "When it comes, and how it was"
        case .conceive: "Your likely fertile days come first"
        case .pregnancy: "Week by week, from your last period"
        }
    }
}
