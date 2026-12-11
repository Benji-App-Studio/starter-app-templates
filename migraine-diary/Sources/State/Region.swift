import Foundation

/// Where the person lives, asked in onboarding. It only changes medication names in the lists.
enum Region: String, CaseIterable, Identifiable, Sendable {
    case northAmerica, europe, japan, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .northAmerica: "North America"
        case .europe: "Europe"
        case .japan: "Japan"
        case .other: "Somewhere else"
        }
    }

    var symbol: String {
        switch self {
        case .northAmerica: "globe.americas"
        case .europe: "globe.europe.africa"
        case .japan: "globe.asia.australia"
        case .other: "globe"
        }
    }

    /// The name the common pain reliever goes by locally.
    var painRelieverName: String {
        switch self {
        case .northAmerica, .japan: "Acetaminophen"
        case .europe, .other: "Paracetamol"
        }
    }
}
