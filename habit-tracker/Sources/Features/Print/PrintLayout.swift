import Foundation

/// How the ground ink lies behind the picture, and how the picture sits on the sheet.
nonisolated enum PrintLayout: Int, CaseIterable, Sendable {
    case sun, sky, full, slope, rings, pattern, horizon, closeUp

    /// How much of the sheet's width the picture takes.
    var pictureSize: Double {
        switch self {
        case .pattern: 0.42
        case .closeUp: 0.86
        default: 0.64
        }
    }

    /// Where the pictures stand, in parts of the sheet.
    var places: [(x: Double, y: Double)] {
        self == .pattern ? [(0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)] : [(0.5, 0.5)]
    }

    /// How much ground ink a point takes, 0 (bare paper) to 1. This is the size of the dot there.
    func ground(x: Double, y: Double) -> Double {
        let fromCenter = ((x - 0.5) * (x - 0.5) + (y - 0.5) * (y - 0.5)).squareRoot()
        return switch self {
        case .sun: fromCenter < 0.41 ? 0.62 : 0
        case .sky: max(0, 0.82 - y * 0.92)
        case .full, .closeUp: 0.6
        case .slope: x + y < 1 ? 0.62 : 0.06
        case .rings: Int(fromCenter * 11) % 2 == 0 ? 0.6 : 0.05
        case .pattern: abs(x - 0.5) < 0.05 || abs(y - 0.5) < 0.05 ? 0 : 0.5
        case .horizon: y > 0.56 ? 0.64 : max(0, 0.3 - fromCenter * 0.5)
        }
    }
}
