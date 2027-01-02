import Foundation

/// Arithmetic on 0xRRGGBB values, so tints worked out from the accent stay exact in both appearances.
enum HexColor {
    /// `base` moved `amount` (0 to 1) of the way towards `target`, channel by channel.
    static func mix(_ base: UInt32, towards target: UInt32, by amount: Double) -> UInt32 {
        let t = min(1, max(0, amount))
        func channel(_ shift: UInt32) -> UInt32 {
            let from = Double((base >> shift) & 0xFF)
            let to = Double((target >> shift) & 0xFF)
            return UInt32((from + (to - from) * t).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }

    /// The contrast of two colours as WCAG counts it, 1 to 21.
    static func contrast(_ a: UInt32, _ b: UInt32) -> Double {
        let first = luminance(a), second = luminance(b)
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    private static func luminance(_ color: UInt32) -> Double {
        func part(_ shift: UInt32) -> Double {
            let value = Double((color >> shift) & 0xFF) / 255
            return value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * part(16) + 0.7152 * part(8) + 0.0722 * part(0)
    }
}
