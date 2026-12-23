import Foundation

/// A small RGB shift, each channel roughly -0.2...0.2. Used for split toning in a film look.
nonisolated struct FilmTint: Sendable, Hashable {
    var r: Double
    var g: Double
    var b: Double

    static let none = FilmTint(r: 0, g: 0, b: 0)
}
