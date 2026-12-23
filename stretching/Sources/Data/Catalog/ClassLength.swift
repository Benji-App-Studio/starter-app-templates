import Foundation

/// The Duration filter.
enum ClassLength: String, CaseIterable, Identifiable, Sendable {
    case short, medium, long

    init(minutes: Int) {
        switch minutes {
        case ..<10: self = .short
        case 10..<20: self = .medium
        default: self = .long
        }
    }

    var id: String { rawValue }

    var title: String {
        switch self {
        case .short: "Short"
        case .medium: "Medium"
        case .long: "Long"
        }
    }

    var range: String {
        switch self {
        case .short: "Under 10 min"
        case .medium: "10 to 20 min"
        case .long: "20 min or more"
        }
    }
}
