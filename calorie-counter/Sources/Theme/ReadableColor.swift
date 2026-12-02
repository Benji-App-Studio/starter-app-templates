import Foundation

/// Keeps the configured accent readable when it is small text. Whatever hex a buyer puts in
/// `Config/App.xcconfig`, the text version is stepped darker (on paper) or lighter (on night paper)
/// until it reaches 4.5:1, so `Theme.accentInk` never needs a second hand-picked value.
enum ReadableColor {
    static let minimumContrast = 4.5

    /// `rgb` moved toward black (light backgrounds) or white (dark backgrounds) in small steps until
    /// it reaches `minimumContrast` against `background`. Returns `rgb` unchanged if it already does.
    static func adjusted(_ rgb: UInt32, on background: UInt32) -> UInt32 {
        let towardWhite = luminance(background) < 0.5
        var color = rgb
        var steps = 0
        while contrast(color, background) < minimumContrast && steps < 40 {
            color = mix(color, towardWhite ? 0xFFFFFF : 0x000000, amount: 0.04)
            steps += 1
        }
        return color
    }

    static func contrast(_ a: UInt32, _ b: UInt32) -> Double {
        let la = luminance(a), lb = luminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    /// WCAG relative luminance.
    private static func luminance(_ rgb: UInt32) -> Double {
        func channel(_ shift: UInt32) -> Double {
            let c = Double((rgb >> shift) & 0xFF) / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0)
    }

    private static func mix(_ a: UInt32, _ b: UInt32, amount: Double) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            let ca = Double((a >> shift) & 0xFF), cb = Double((b >> shift) & 0xFF)
            return UInt32((ca + (cb - ca) * amount).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }
}
