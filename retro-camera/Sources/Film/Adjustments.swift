import Foundation

/// Manual tweaks on top of a film. Every value is -1...1 (0 = untouched); sharpness, grain and
/// vignette run 0...1.
nonisolated struct Adjustments: Codable, Sendable, Hashable {
    var exposure: Double = 0
    var brightness: Double = 0
    var contrast: Double = 0
    var highlights: Double = 0
    var shadows: Double = 0
    var saturation: Double = 0
    var warmth: Double = 0
    var sharpness: Double = 0
    var grain: Double = 0
    var vignette: Double = 0

    var isNeutral: Bool { self == Adjustments() }
}
