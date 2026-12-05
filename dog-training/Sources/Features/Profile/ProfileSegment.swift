import Foundation

/// The two halves of the profile.
enum ProfileSegment: String, CaseIterable, Identifiable {
    case info, moments

    var id: String { rawValue }

    var title: String {
        switch self {
        case .info: "Profile info"
        case .moments: "Moments"
        }
    }
}
