import SwiftUI

/// One paint color as 0xRRGGBB. Palettes, swatches, recent colors and the engine all use this.
nonisolated struct Paint: Hashable, Codable, Sendable, Identifiable {
    let hex: UInt32

    var id: UInt32 { hex }
    var red: Double { Double((hex >> 16) & 0xFF) / 255 }
    var green: Double { Double((hex >> 8) & 0xFF) / 255 }
    var blue: Double { Double(hex & 0xFF) / 255 }
    var color: Color { Color(hex: hex) }
    var cgColor: CGColor { CGColor(red: red, green: green, blue: blue, alpha: 1) }

    /// "#RRGGBB".
    var hexString: String { String(format: "#%06X", hex) }

    /// Perceived brightness, 0 to 1. Used to pick a mark that shows on the swatch.
    var luminance: Double { 0.299 * red + 0.587 * green + 0.114 * blue }

    static let black = Paint(hex: 0x1F1A17)
    static let white = Paint(hex: 0xFFFFFF)

    init(hex: UInt32) {
        self.hex = hex & 0xFFFFFF
    }

    init(red: Double, green: Double, blue: Double) {
        let r = UInt32((min(max(red, 0), 1) * 255).rounded())
        let g = UInt32((min(max(green, 0), 1) * 255).rounded())
        let b = UInt32((min(max(blue, 0), 1) * 255).rounded())
        self.init(hex: (r << 16) | (g << 8) | b)
    }

    /// Hue, saturation and brightness, each 0 to 1.
    init(hue: Double, saturation: Double, brightness: Double) {
        let h = (hue - hue.rounded(.down)) * 6
        let c = brightness * saturation
        let x = c * (1 - abs(h.truncatingRemainder(dividingBy: 2) - 1))
        let m = brightness - c
        let (r, g, b): (Double, Double, Double)
        switch Int(h) {
        case 0: (r, g, b) = (c, x, 0)
        case 1: (r, g, b) = (x, c, 0)
        case 2: (r, g, b) = (0, c, x)
        case 3: (r, g, b) = (0, x, c)
        case 4: (r, g, b) = (x, 0, c)
        default: (r, g, b) = (c, 0, x)
        }
        self.init(red: r + m, green: g + m, blue: b + m)
    }

    /// Reads "#RRGGBB" or "RRGGBB"; nil for anything else.
    init?(hexString: String) {
        let trimmed = hexString.trimmingCharacters(in: .whitespaces).replacing("#", with: "")
        guard trimmed.count == 6, let value = UInt32(trimmed, radix: 16) else { return nil }
        self.init(hex: value)
    }

    var hsb: (hue: Double, saturation: Double, brightness: Double) {
        let maxValue = max(red, green, blue)
        let minValue = min(red, green, blue)
        let delta = maxValue - minValue
        var hue = 0.0
        if delta > 0 {
            if maxValue == red {
                hue = ((green - blue) / delta).truncatingRemainder(dividingBy: 6)
            } else if maxValue == green {
                hue = (blue - red) / delta + 2
            } else {
                hue = (red - green) / delta + 4
            }
            hue /= 6
            if hue < 0 { hue += 1 }
        }
        return (hue, maxValue == 0 ? 0 : delta / maxValue, maxValue)
    }

    /// Mixes toward another paint: 0 keeps this one, 1 gives the other.
    func mixed(with other: Paint, amount: Double) -> Paint {
        let t = min(max(amount, 0), 1)
        return Paint(
            red: red + (other.red - red) * t,
            green: green + (other.green - green) * t,
            blue: blue + (other.blue - blue) * t
        )
    }

    /// The shade slider: 0 is a light tint, 0.5 is this paint, 1 is a dark shade.
    func shaded(_ position: Double) -> Paint {
        let p = min(max(position, 0), 1)
        if p < 0.5 {
            return mixed(with: .white, amount: (0.5 - p) * 1.5)
        }
        return mixed(with: Paint(hex: 0x000000), amount: (p - 0.5) * 1.4)
    }
}
