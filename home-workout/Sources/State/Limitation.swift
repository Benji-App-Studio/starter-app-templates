import Foundation

/// Something to work around. Each one swaps the moves that strain it for gentler ones.
enum Limitation: String, CaseIterable, Identifiable {
    case wrists, jumps, knees

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wrists: "Wrist pain"
        case .jumps: "No jumping"
        case .knees: "Knee pain"
        }
    }

    var detail: String {
        switch self {
        case .wrists: "Push-ups, dips and planks on hands become floor moves"
        case .jumps: "Quiet, low-impact versions of the cardio moves"
        case .knees: "No deep squats, lunges or step-ups"
        }
    }

    var symbol: String {
        switch self {
        case .wrists: "hand.raised"
        case .jumps: "figure.jumprope"
        case .knees: "figure.walk"
        }
    }

    /// Used in "Swapped for your wrists".
    var reason: String {
        switch self {
        case .wrists: "your wrists"
        case .jumps: "no jumping"
        case .knees: "your knees"
        }
    }
}

extension Set where Element == Limitation {
    /// Lets a switch bind to one limitation: `$model.limitations[contains: .wrists]`.
    subscript(contains limitation: Limitation) -> Bool {
        get { contains(limitation) }
        set {
            if newValue { insert(limitation) } else { remove(limitation) }
        }
    }
}
