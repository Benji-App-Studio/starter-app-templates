import UIKit

/// Turns a full-color icon into a flat two-ink one: dark parts become the outline, the rest the ink,
/// and the brightest parts let the paper through.
nonisolated enum InkStamp {
    private static let side = 156

    static func make(from image: UIImage, ink: UInt32, isDark: Bool) -> UIImage {
        var bytes = PixelBuffer.cut(image, side: side)
        let inkColor = parts(ink)
        let line = parts(isDark ? 0xFAF0DE : 0x20223F)
        let paper = parts(isDark ? 0x211F31 : 0xFFFFFF)
        let bright = mix(inkColor, paper, isDark ? 0.45 : 0.72)
        for index in 0..<(side * side) {
            let alpha = Double(bytes[index * 4 + 3]) / 255
            guard alpha > 0 else { continue }
            // The bytes are already multiplied by alpha, so soft edges must be brought back first.
            let light = min(1, PixelBuffer.light(bytes, index) / alpha)
            let body = mix(inkColor, bright, ramp(light, from: 0.80, to: 0.92))
            let color = mix(line, body, ramp(light, from: 0.40, to: 0.52))
            bytes[index * 4] = UInt8(color.0 * alpha * 255)
            bytes[index * 4 + 1] = UInt8(color.1 * alpha * 255)
            bytes[index * 4 + 2] = UInt8(color.2 * alpha * 255)
        }
        return PixelBuffer.image(from: bytes, side: side)
    }

    private static func parts(_ hex: UInt32) -> (Double, Double, Double) {
        (Double((hex >> 16) & 0xFF) / 255, Double((hex >> 8) & 0xFF) / 255, Double(hex & 0xFF) / 255)
    }

    private static func mix(_ a: (Double, Double, Double), _ b: (Double, Double, Double), _ t: Double) -> (Double, Double, Double) {
        (a.0 + (b.0 - a.0) * t, a.1 + (b.1 - a.1) * t, a.2 + (b.2 - a.2) * t)
    }

    private static func ramp(_ value: Double, from low: Double, to high: Double) -> Double {
        max(0, min(1, (value - low) / (high - low)))
    }
}
