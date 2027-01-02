import SwiftUI

/// The colours of a flower. Two ends for each petal: near the heart and at the tip.
struct PetalPalette {
    struct Pair { let heart: Color, tip: Color, edge: Color }
    let rose: Pair, plain: Pair, gold: Pair, bloom: Pair, closed: Pair
    let heart: Color, heartEdge: Color, seed: Color, pollen: Color, shade: Color

    func pair(_ kind: Petal.Kind) -> Pair {
        switch kind {
        case .rose: rose
        case .plain: plain
        case .gold: gold
        case .bloom: bloom
        }
    }

    private static func hex(_ value: UInt32) -> Color {
        Color(red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255)
    }
    private static func pair(_ heart: UInt32, _ tip: UInt32, _ edge: UInt32) -> Pair { Pair(heart: hex(heart), tip: hex(tip), edge: hex(edge)) }

    /// The accent of the app colours the period petals, so a new brand colour reaches the flower.
    static func living(accent: UInt32, isDark: Bool) -> PetalPalette {
        let rose = pair(HexColor.mix(accent, towards: 0x5A0726, by: 0.42), HexColor.mix(accent, towards: 0xB3123F, by: isDark ? 0.12 : 0.22), HexColor.mix(accent, towards: 0xFFFFFF, by: 0.35))
        return isDark
            ? PetalPalette(rose: rose, plain: pair(0xA9708F, 0xEDC4D8, 0xFFEAF3), gold: pair(0xC98A2C, 0xF8CF74, 0xFFEDBE), bloom: pair(0xE07B1F, 0xFFC046, 0xFFF0C2),
                           closed: pair(0x4F7A5E, 0x86A98A, 0xB5CBB0), heart: hex(0x6B2A45), heartEdge: hex(0x3E1529), seed: hex(0xF6C65B), pollen: hex(0x8A4A07), shade: hex(0x14060F))
            : PetalPalette(rose: rose, plain: pair(0xDD7FA5, 0xFBC6DA, 0xFFF3F8), gold: pair(0xEDA73B, 0xFFDC8C, 0xFFF6DB), bloom: pair(0xEA7F1E, 0xFFC044, 0xFFF2CC),
                           closed: pair(0x5E8F6C, 0xA3C7A1, 0xD3E6CE), heart: hex(0x8C3256), heartEdge: hex(0x641E3B), seed: hex(0xF8CB62), pollen: hex(0x9A5208), shade: hex(0x6B1F3D))
    }

    /// Dried between two sheets of paper: the same hues, quieter.
    static let pressed = PetalPalette(rose: pair(0x7E2B3F, 0xB45468, 0x8E3A4D), plain: pair(0xC79AA0, 0xE6CBC9, 0xCBA5A4), gold: pair(0xBF8636, 0xDDB66C, 0xB98C45),
                                      bloom: pair(0xB5641F, 0xDB9540, 0xA8641F), closed: pair(0x8A936D, 0xB4B896, 0x8A936D), heart: hex(0x6E4630), heartEdge: hex(0x52311F), seed: hex(0xC79A52), pollen: hex(0x6E420F), shade: hex(0x5B3A2A))
}
