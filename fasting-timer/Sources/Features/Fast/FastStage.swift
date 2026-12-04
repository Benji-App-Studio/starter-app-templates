import Foundation

/// The named stretches of a fast shown around the ring. Names describe time, not what the body
/// does; edit them here.
nonisolated enum FastStage: CaseIterable, Sendable {
    case digesting, settling, fasting, deep

    /// The hour each stage starts.
    var startHour: Double {
        switch self {
        case .digesting: 0
        case .settling: 4
        case .fasting: 8
        case .deep: 12
        }
    }

    var title: String {
        switch self {
        case .digesting: "Digesting"
        case .settling: "Settling"
        case .fasting: "Fasting"
        case .deep: "Deep fast"
        }
    }

    var symbol: String {
        switch self {
        case .digesting: "fork.knife"
        case .settling: "leaf.fill"
        case .fasting: "flame.fill"
        case .deep: "sparkles"
        }
    }

    static func stage(atHours hours: Double) -> FastStage {
        allCases.last { hours >= $0.startHour } ?? .digesting
    }
}
