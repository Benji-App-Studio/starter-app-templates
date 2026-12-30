import SwiftUI

/// The line of a water surface: a few slow sines, so it never repeats in an obvious way. `time` is in
/// seconds; `strength` 0 is a mirror, 1 is open water.
struct Swell {
    var amplitude: CGFloat
    var length: CGFloat
    var speed: Double
    var phase: Double

    /// How far the surface is above its level at `x`.
    func height(at x: CGFloat, time: Double, strength: Double) -> CGFloat {
        let along = Double(x / length) * 2 * .pi
        let wave = sin(along + time * speed + phase)
            + 0.45 * sin(along * 1.7 - time * speed * 0.7 + phase * 2.1)
            + 0.2 * sin(along * 3.1 + time * speed * 1.4 + phase * 0.6)
        return amplitude * CGFloat(wave * strength) / 1.65
    }

    /// The surface as an open line across `width` at `level`.
    func line(width: CGFloat, level: CGFloat, time: Double, strength: Double) -> Path {
        var path = Path()
        var x: CGFloat = 0
        path.move(to: CGPoint(x: 0, y: level - height(at: 0, time: time, strength: strength)))
        while x < width {
            x = min(x + 6, width)
            path.addLine(to: CGPoint(x: x, y: level - height(at: x, time: time, strength: strength)))
        }
        return path
    }

    /// Everything under the surface, down to `bottom`.
    func body(width: CGFloat, level: CGFloat, bottom: CGFloat, time: Double, strength: Double) -> Path {
        var path = line(width: width, level: level, time: time, strength: strength)
        path.addLine(to: CGPoint(x: width, y: bottom))
        path.addLine(to: CGPoint(x: 0, y: bottom))
        path.closeSubpath()
        return path
    }
}
