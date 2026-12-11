import Foundation

/// The built-in themes and mixes. Add a theme here (and its image set, if it has one).
enum ThemeCatalog {
    static let defaultID = "field"

    static let all: [CardTheme] = [
        CardTheme(id: "field", name: "Marigold field", background: .image("bg-field"), font: .serif, lightText: true, scrim: 0.22, isFree: true, tags: [.photos]),
        CardTheme(id: "paper", name: "Paper", background: .gradient([0xFDF8EC, 0xF8E6BD]), font: .serif, lightText: false, isFree: true, tags: [.colors]),
        CardTheme(id: "forest", name: "Pines", background: .image("bg-forest"), font: .futura, lightText: true, uppercase: true, scrim: 0.24, isFree: true, tags: [.photos, .dark]),
        CardTheme(id: "dusksea", name: "Dusk sea", background: .image("bg-dusksea"), font: .didot, lightText: true, scrim: 0.12, isFree: true, tags: [.photos, .dark]),
        CardTheme(id: "clouds", name: "Above the clouds", background: .image("bg-clouds"), font: .rounded, lightText: true, scrim: 0.26, isFree: true, tags: [.photos]),
        CardTheme(id: "evergreen", name: "Evergreen", background: .gradient([0x26463A, 0x122019]), font: .serifItalic, lightText: true, isFree: true, tags: [.colors, .dark]),
        CardTheme(id: "dunes", name: "Dunes", background: .image("bg-dunes"), font: .avenir, lightText: true, scrim: 0.28, tags: [.photos]),
        CardTheme(id: "night", name: "Night sky", background: .image("bg-night"), font: .mono, lightText: true, scrim: 0.05, tags: [.photos, .dark]),
        CardTheme(id: "lake", name: "Still lake", background: .image("bg-lake"), font: .serifItalic, lightText: true, scrim: 0.26, tags: [.photos]),
        CardTheme(id: "rain", name: "Rain", background: .image("bg-rain"), font: .typewriter, lightText: true, scrim: 0.3, tags: [.photos, .dark]),
        CardTheme(id: "plaster", name: "Afternoon wall", background: .image("bg-plaster"), font: .baskerville, lightText: false, tags: [.photos]),
        CardTheme(id: "autumn", name: "Autumn path", background: .image("bg-autumn"), font: .copperplate, lightText: true, scrim: 0.38, tags: [.photos, .seasonal]),
        CardTheme(id: "snow", name: "First snow", background: .image("bg-snow"), font: .sans, lightText: true, scrim: 0.3, tags: [.photos, .seasonal]),
        CardTheme(id: "blossom", name: "Blossom", background: .image("bg-blossom"), font: .script, lightText: false, tags: [.photos, .seasonal]),
        CardTheme(id: "amber", name: "Amber", background: .gradient([0xF3B33D, 0xDB7A12]), font: .rounded, lightText: true, tags: [.colors]),
        CardTheme(id: "blush", name: "Blush", background: .gradient([0xF8DAD2, 0xECAEA2]), font: .didot, lightText: false, tags: [.colors]),
        CardTheme(id: "sky", name: "Sky", background: .gradient([0xD6ECF5, 0x9CCBE2]), font: .sans, lightText: false, tags: [.colors]),
        CardTheme(id: "plum", name: "Plum", background: .gradient([0x533A7B, 0x1D1B3D]), font: .futura, lightText: true, uppercase: true, tags: [.colors, .dark]),
        CardTheme(id: "sage", name: "Sage", background: .gradient([0xD3DFCA, 0xA5BD9C]), font: .typewriter, lightText: false, tags: [.colors]),
        CardTheme(id: "midnight", name: "Midnight", background: .gradient([0x1B2430, 0x0A0E14]), font: .mono, lightText: true, tags: [.colors, .dark]),
        CardTheme(id: "clay", name: "Clay", background: .gradient([0xC9714F, 0x8E3F2A]), font: .baskerville, lightText: true, tags: [.colors]),
        CardTheme(id: "lilac", name: "Lilac", background: .gradient([0xE6DBF2, 0xC2AEDD]), font: .script, lightText: false, tags: [.colors]),
    ]

    /// The six offered on the onboarding theme step. All free.
    static let starters: [CardTheme] = all.filter(\.isFree)

    static let mixes: [ThemeMix] = [
        ThemeMix(id: "garden", name: "Garden", themeIDs: ["field", "blossom", "forest", "plaster"]),
        ThemeMix(id: "after-dark", name: "After dark", themeIDs: ["night", "dusksea", "rain", "midnight", "plum"]),
        ThemeMix(id: "seasons", name: "Seasons", themeIDs: ["autumn", "snow", "blossom", "field"]),
        ThemeMix(id: "paper-ink", name: "Paper & ink", themeIDs: ["paper", "sage", "blush", "sky", "lilac"]),
    ]

    static func theme(id: String) -> CardTheme? {
        all.first { $0.id == id }
    }

    static func mix(id: String) -> ThemeMix? {
        mixes.first { $0.id == id }
    }

    static var fallback: CardTheme { theme(id: defaultID) ?? all[0] }
}
