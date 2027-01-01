import CoreGraphics
import Foundation

/// A stream of one drink, falling from the top of the screen.
nonisolated struct Pour: Identifiable {
    let id = UUID()
    let color: UInt32
    let x: CGFloat
    let start: TimeInterval
    /// How long the stream runs.
    let length: TimeInterval

    static let gravity: CGFloat = 3600
    /// How long the front of a stream needs to fall `distance` points.
    static func fallTime(to distance: CGFloat) -> TimeInterval { TimeInterval((2 * max(distance, 1) / gravity).squareRoot()) }
    static func fallen(after seconds: TimeInterval) -> CGFloat { gravity * CGFloat(seconds * seconds) / 2 }
}

/// The colour of a drink, spreading under the surface until it is gone.
nonisolated struct Cloud {
    static let life: TimeInterval = 4.2
    let pour: UUID
    let color: UInt32
    let x: CGFloat
    let start: TimeInterval
}

nonisolated struct Drop {
    var x: CGFloat
    var y: CGFloat
    let color: UInt32
    var speed: CGSize
    let radius: CGFloat
}

nonisolated struct Bubble {
    let x: CGFloat
    var y: CGFloat
    let radius: CGFloat
}

/// Something that floats: it follows the surface with its own weight, and leans with the slope.
nonisolated struct FloatState {
    var y: CGFloat = 2000
    var angle: CGFloat = 0
    private var speed: CGFloat = 0
    private var turn: CGFloat = 0

    init(y: CGFloat = 2000) { self.y = y }

    mutating func push(_ by: CGFloat) { speed += by }

    mutating func fall(_ dt: CGFloat) {
        speed += 2600 * dt
        y += speed * dt
        angle = 0
    }

    mutating func follow(height: CGFloat, slope: CGFloat, dt: CGFloat) {
        if y > 1900 { y = height }
        speed += ((height - y) * 120 - speed * 11) * dt
        y += speed * dt
        turn += ((atan(slope) * 0.9 - angle) * 46 - turn * 5) * dt
        angle += turn * dt
    }
}
