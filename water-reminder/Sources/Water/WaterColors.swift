import SwiftUI

/// The colours of the water, worked out from the accent in `Config/App.xcconfig`. The accent is made darker until
/// white words on it reach 4.5:1, so any brand colour gives water that can be read.
struct WaterColors {
    let back: Color
    let top: Color
    let deep: Color
    let line: Color

    init(_ scheme: ColorScheme) {
        let isDark = scheme == .dark
        let base = Self.readable(isDark ? AppConfig.accentDark : AppConfig.accentLight, ratio: isDark ? 5.6 : 4.6)
        top = Color(hex: base)
        deep = Color(hex: HexColor.mix(base, towards: 0x031A2B, by: isDark ? 0.62 : 0.5))
        back = Color(hex: HexColor.mix(base, towards: 0xFFFFFF, by: isDark ? 0.14 : 0.3))
        line = Color.white.opacity(isDark ? 0.5 : 0.75)
    }

    static func readable(_ color: UInt32, ratio: Double) -> UInt32 {
        var result = color
        for _ in 0..<40 where HexColor.contrast(0xFFFFFF, result) < ratio {
            result = HexColor.mix(result, towards: 0x032033, by: 0.06)
        }
        return result
    }
}
