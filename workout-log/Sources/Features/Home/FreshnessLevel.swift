import SwiftUI

/// How rested a muscle is on the Recovery Zone map, from `RecoveryMath.freshness`.
enum FreshnessLevel: CaseIterable {
    case fresh, recovering, sore

    init(_ freshness: Double) {
        switch freshness {
        case 0.9...: self = .fresh
        case 0.5..<0.9: self = .recovering
        default: self = .sore
        }
    }

    var title: String {
        switch self {
        case .fresh: "Fresh"
        case .recovering: "Recovering"
        case .sore: "Sore"
        }
    }

    var tint: Color {
        switch self {
        case .fresh: Theme.success
        case .recovering: Theme.gold
        case .sore: Theme.record
        }
    }
}
