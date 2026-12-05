import Foundation

/// The palettes that ship with the app. Each has nine paints: the row under the canvas shows them
/// all. The first one is the default; the onboarding quiz offers `quizIDs`.
enum PaletteConfig {
    static let defaultID = "orchard"

    static let palettes: [ColorPalette] = [
        palette("orchard", "Orchard", [0x6B3A2E, 0xD08A5B, 0xF2C4A0, 0x8C4FA3, 0x5B76C2, 0x6E9E63, 0xE9C653, 0xDD5B45, 0xC21F2B]),
        palette("sorbet", "Sorbet", [0x6FCB8B, 0x4E8FC4, 0xAB3B62, 0xDB5FA0, 0x3F7B5E, 0xE4D97A, 0xEC8A63, 0x8249B0, 0xD63C83]),
        palette("carnival", "Carnival", [0x0B5454, 0xA5E256, 0xE15626, 0x8F1452, 0x23213F, 0x12D377, 0xF4BB36, 0xE30B3C, 0x5E0A52]),
        palette("afterglow", "Afterglow", [0x7F0062, 0xF012BE, 0xF07A7A, 0x18E1F2, 0x48003A, 0xF200F2, 0xEE0A8A, 0x54F7F0, 0x0D5F7F]),
        palette("tidepool", "Tidepool", [0x9AD8D2, 0xB7E2BC, 0xF5CD57, 0xEA580C, 0x66D6E1, 0xA5DAD6, 0xDCE2CC, 0xE4732F, 0xD0413A]),
        palette("prism", "Prism", [0x4A8AE0, 0xB7F07A, 0xFFFF1F, 0xF05E0A, 0xA406D6, 0x4EEDB5, 0x5BFF45, 0xF59E0B, 0xE30A0A]),
        palette("meadow", "Meadow", [0x2F5D3A, 0x6FA85B, 0xB9D77A, 0xF3E9A9, 0xE8B04A, 0xD9774A, 0x8A5A3C, 0x7FB7C9, 0x3F6F8F]),
        palette("dusk", "Dusk", [0x1E2340, 0x3A3F7A, 0x6A5FB0, 0xA98BD6, 0xE7B6D9, 0xF5D3B8, 0xF0A07A, 0xC7566B, 0x7A2C55]),
        palette("porcelain", "Porcelain", [0xF7EDE2, 0xF5CAC3, 0xF28482, 0x84A59D, 0xF6BD60, 0xB8C0FF, 0xCDB4DB, 0x9BC1BC, 0x5C6B73]),
        palette("graphite", "Graphite", [0x111111, 0x2E2E2E, 0x4D4D4D, 0x6E6E6E, 0x8F8F8F, 0xB0B0B0, 0xCFCFCF, 0xE6E6E6, 0xFFFFFF]),
    ]

    /// The palettes the onboarding question shows, in order.
    static let quizIDs = ["sorbet", "carnival", "afterglow", "tidepool", "prism", "meadow", "dusk"]

    static func palette(id: String) -> ColorPalette? {
        palettes.first { $0.id == id }
    }

    private static func palette(_ id: String, _ name: String, _ hexes: [UInt32]) -> ColorPalette {
        ColorPalette(id: id, name: name, paints: hexes.map(Paint.init(hex:)))
    }
}
