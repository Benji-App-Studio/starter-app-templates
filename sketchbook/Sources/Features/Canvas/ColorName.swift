import UIKit

/// Plain words for colours, for VoiceOver, and the shades a new palette starts from.
enum ColorName {
    static func describe(_ hex: UInt32) -> String {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        UIColor(rgb: hex).getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        if brightness < 0.18 { return "Black" }
        if saturation < 0.12 { return brightness > 0.9 ? "White" : (brightness > 0.55 ? "Light grey" : "Grey") }
        let names = ["Red", "Orange", "Yellow", "Lime", "Green", "Teal", "Blue", "Indigo", "Purple", "Pink", "Red"]
        let name = names[min(Int((hue * 10).rounded()), names.count - 1)]
        if brightness < 0.45 { return "Dark \(name.lowercased())" }
        if saturation < 0.45 { return "Soft \(name.lowercased())" }
        return name
    }

    /// Nine steps from light to dark around one colour.
    static func shades(of hex: UInt32) -> [UInt32] {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        UIColor(rgb: hex).getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        return (0..<Palette.swatchCount).map { step in
            let t = CGFloat(step) / CGFloat(Palette.swatchCount - 1)
            let color = UIColor(hue: hue, saturation: max(0.08, saturation * (0.35 + t * 0.65)), brightness: 0.98 - t * 0.72, alpha: 1)
            return color.rgbHex
        }
    }
}
