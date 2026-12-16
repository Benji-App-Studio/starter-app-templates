import SwiftUI

/// What each diaper texture and color chip shows. Colors here are the stool colors themselves (data, not
/// theme), so they stay the same in light and dark. Texture glyphs stand in until hand-drawn art lands.
enum DiaperSwatch {
    static func color(_ name: String) -> Color {
        switch name {
        case "Black": Color(light: 0x2E2622, dark: 0x2E2622)
        case "Green": Color(light: 0x7DAF4B, dark: 0x7DAF4B)
        case "Yellow": Color(light: 0xE6BE45, dark: 0xE6BE45)
        case "Brown": Color(light: 0x7B5228, dark: 0x7B5228)
        case "Red": Color(light: 0xD0413A, dark: 0xD0413A)
        default: Color(light: 0xCAC6C1, dark: 0xCAC6C1)
        }
    }

    /// The hand-drawn texture icon for a texture name.
    static func art(_ texture: String) -> String { "diaper-" + texture.lowercased() }

    static func symbol(_ texture: String) -> String {
        switch texture {
        case "Runny": "drop.fill"
        case "Mucousy": "humidity.fill"
        case "Mushy": "cloud.fill"
        case "Solid": "capsule.fill"
        default: "circle.grid.2x2.fill"
        }
    }
}
