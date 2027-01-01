import CoreGraphics
import Foundation

/// The top of the water as a row of springs. Each column pulls on its neighbours, so a push in one place
/// travels along the surface, comes back from the glass and dies away.
nonisolated struct WaterSurface {
    static let count = 61
    private(set) var heights = [CGFloat](repeating: 0, count: count)
    private var speeds = [CGFloat](repeating: 0, count: count)

    /// How quickly a wave travels, how strongly the surface goes back to flat, and how fast it calms down.
    private let tension: CGFloat = 1500
    private let pull: CGFloat = 9
    private let drag: CGFloat = 1.5
    /// Steps longer than this make the springs explode.
    private let longestStep: CGFloat = 1 / 120

    mutating func advance(by seconds: CGFloat) {
        var left = min(seconds, 0.05)
        while left > 0 {
            step(min(left, longestStep))
            left -= longestStep
        }
    }

    private mutating func step(_ dt: CGFloat) {
        let last = Self.count - 1
        for i in 0...last {
            let before = heights[max(0, i - 1)], after = heights[min(last, i + 1)]
            let force = tension * (before + after - 2 * heights[i]) - pull * heights[i] - drag * speeds[i]
            speeds[i] += force * dt
        }
        // The water that goes down in one place comes up in another.
        let mean = speeds.reduce(0, +) / CGFloat(Self.count)
        for i in 0...last { heights[i] += (speeds[i] - mean) * dt }
    }

    /// Pushes the surface at `x` (0 to 1). Positive goes up.
    mutating func push(at x: CGFloat, by speed: CGFloat, width: CGFloat = 0.07) {
        for i in 0..<Self.count {
            let distance = (CGFloat(i) / CGFloat(Self.count - 1) - x) / width
            speeds[i] += speed * exp(-distance * distance)
        }
    }

    mutating func flatten() {
        heights = [CGFloat](repeating: 0, count: Self.count)
        speeds = heights
    }

    /// The height at `x` (0 to 1), between two columns.
    func height(at x: CGFloat) -> CGFloat {
        let place = min(max(x, 0), 1) * CGFloat(Self.count - 1)
        let low = Int(place)
        let high = min(low + 1, Self.count - 1)
        return heights[low] + (heights[high] - heights[low]) * (place - CGFloat(low))
    }
}
