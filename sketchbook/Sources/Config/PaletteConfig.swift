import Foundation

/// The palettes a new install starts with. "Reset colour palettes" in Canvas settings brings these back.
enum PaletteConfig {
    static let defaults: [Palette] = [
        Palette(id: "essentials", name: "Essentials", colors: [
            0x1C1A17, 0x5E5A52, 0xC2553A, 0xE8A030, 0xF2D35B, 0x4E8A5E, 0x2F6FA8, 0x6B4E9B, 0xFFFFFF,
        ], isBuiltIn: true),
        Palette(id: "earth", name: "Earth", colors: [
            0x3B2A20, 0x7A4E2D, 0xB98B5A, 0xD9B98C, 0x6F7D4F, 0x8FA89A, 0x2F5D50, 0x9C6B6B, 0xEFE6D6,
        ], isBuiltIn: true),
        Palette(id: "bright", name: "Bright", colors: [
            0xE6394A, 0xF2844B, 0xF7C548, 0x9BD14B, 0x2BB3A3, 0x3A86FF, 0x8E5CF7, 0xF06EB2, 0x23262B,
        ], isBuiltIn: true),
    ]

    static let defaultColor: UInt32 = 0x1C1A17
}
