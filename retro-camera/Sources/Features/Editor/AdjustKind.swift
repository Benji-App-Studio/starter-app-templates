import Foundation

/// One slider in the Adjust tool, mapped onto a field of `Adjustments`.
enum AdjustKind: String, CaseIterable, Identifiable {
    case exposure, brightness, contrast, highlights, shadows, saturation, warmth, sharpness, grain, vignette

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var symbol: String {
        switch self {
        case .exposure: "plusminus.circle"
        case .brightness: "sun.max"
        case .contrast: "circle.lefthalf.filled"
        case .highlights: "circle.tophalf.filled"
        case .shadows: "circle.bottomhalf.filled"
        case .saturation: "drop"
        case .warmth: "thermometer.medium"
        case .sharpness: "triangle"
        case .grain: "circle.dotted"
        case .vignette: "circle.dashed"
        }
    }

    /// Sharpness, grain and vignette only add; the rest go both ways.
    var range: ClosedRange<Double> {
        switch self {
        case .sharpness, .grain, .vignette: 0...1
        default: -1...1
        }
    }

    var keyPath: WritableKeyPath<Adjustments, Double> {
        switch self {
        case .exposure: \.exposure
        case .brightness: \.brightness
        case .contrast: \.contrast
        case .highlights: \.highlights
        case .shadows: \.shadows
        case .saturation: \.saturation
        case .warmth: \.warmth
        case .sharpness: \.sharpness
        case .grain: \.grain
        case .vignette: \.vignette
        }
    }
}
