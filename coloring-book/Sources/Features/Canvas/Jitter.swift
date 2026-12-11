import Foundation

/// A small, fast random source for brush texture. Seeded per stroke so a stroke looks the same
/// while it is drawn and after it lands.
struct Jitter {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    /// The next value from 0 up to (not including) 1.
    mutating func unit() -> CGFloat {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return CGFloat(state % 10_000) / 10_000
    }

    /// A point spread evenly over a disc.
    mutating func point(around center: CGPoint, radius: CGFloat) -> CGPoint {
        let angle = unit() * 2 * .pi
        let distance = radius * unit().squareRoot()
        return CGPoint(x: center.x + cos(angle) * distance, y: center.y + sin(angle) * distance)
    }
}
