import Foundation

/// The palettes that ship with the app. Each has nine paints: the row under the canvas shows them
/// all. The first one is the default; the onboarding quiz offers `quizIDs`.
enum PaletteConfig {
    static let defaultID = "orchard"

    static let palettes: [ColorPalette] = [
        palette("orchard", "Orchard", [0x7A3E2B, 0xC8553D, 0xF28F3B, 0xFFD5C2, 0x588B8B, 0x2D3047, 0x93B7BE, 0xA7C957, 0xBC4749]),
        palette("sorbet", "Sorbet", [0xFF8FA3, 0xFFB3C1, 0xFFD6A5, 0xFDFFB6, 0xCAFFBF, 0x9BF6FF, 0xA0C4FF, 0xBDB2FF, 0xFFC6FF]),
        palette("carnival", "Carnival", [0xD7263D, 0xF46036, 0xF9C80E, 0x2E294E, 0x1B998B, 0xC5D86D, 0x662E9B, 0xEA3788, 0x43BCCD]),
        palette("afterglow", "Afterglow", [0x2B1055, 0x5C3C92, 0x7597DE, 0xBFE9FF, 0xF7B267, 0xF79D65, 0xF4845F, 0xF27059, 0xFF6E7F]),
        palette("tidepool", "Tidepool", [0x05668D, 0x028090, 0x00A896, 0x02C39A, 0xF0F3BD, 0x7FB7BE, 0xD3F3EE, 0xDACC3E, 0xBC2C1A]),
        palette("prism", "Prism", [0xE63946, 0xF4A261, 0xE9C46A, 0x8AC926, 0x2A9D8F, 0x1982C4, 0x4361EE, 0x6A4C93, 0xF72585]),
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
