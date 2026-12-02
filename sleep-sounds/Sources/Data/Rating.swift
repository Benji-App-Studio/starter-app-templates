import Foundation

/// How a night went, if the person said.
nonisolated enum Rating: String, CaseIterable, Identifiable, Sendable {
    case rough, okay, rested

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rough: "Rough"
        case .okay: "Okay"
        case .rested: "Rested"
        }
    }
}
