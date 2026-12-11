import Foundation

/// Every film the app ships. Order is the order of the film strip. The first four are free.
nonisolated enum FilmCatalog {
    static let original = FilmPreset(
        id: "original", name: "Original", note: "No film, just the photo.", isPro: false, look: .identity
    )

    static let all: [FilmPreset] = [
        FilmPreset(
            id: "honey200", name: "Honey 200", note: "Warm skin, soft gold light.", isPro: false,
            look: FilmLook(
                red: [0.04, 0.29, 0.56, 0.80, 0.98],
                green: [0.03, 0.26, 0.51, 0.76, 0.95],
                blue: [0.05, 0.22, 0.44, 0.68, 0.88],
                saturation: 1.08,
                shadowTint: FilmTint(r: 0.02, g: 0.01, b: -0.01),
                highlightTint: FilmTint(r: 0.03, g: 0.015, b: -0.03),
                grain: 0.22, vignette: 0.18
            )
        ),
        FilmPreset(
            id: "tidewater400", name: "Tidewater 400", note: "Cool greens, teal shadows.", isPro: false,
            look: FilmLook(
                red: [0.03, 0.23, 0.49, 0.76, 0.97],
                green: [0.05, 0.27, 0.52, 0.77, 0.97],
                blue: [0.08, 0.29, 0.52, 0.75, 0.95],
                saturation: 0.92,
                shadowTint: FilmTint(r: -0.03, g: 0.02, b: 0.03),
                highlightTint: FilmTint(r: 0.02, g: 0.01, b: -0.01),
                grain: 0.28, vignette: 0.15
            )
        ),
        FilmPreset(
            id: "ash400", name: "Ash 400", note: "Black and white with bite.", isPro: false,
            look: FilmLook(
                red: [0.02, 0.18, 0.48, 0.82, 1.0],
                green: [0.02, 0.18, 0.48, 0.82, 1.0],
                blue: [0.02, 0.18, 0.48, 0.82, 1.0],
                mono: true, grain: 0.42, vignette: 0.28
            )
        ),
        FilmPreset(
            id: "pocketflash", name: "Pocket Flash", note: "Throwaway camera, flash on.", isPro: false,
            look: FilmLook(
                red: [0.0, 0.24, 0.55, 0.84, 1.0],
                green: [0.02, 0.27, 0.56, 0.83, 0.98],
                blue: [0.04, 0.25, 0.50, 0.76, 0.93],
                saturation: 1.18,
                shadowTint: FilmTint(r: -0.02, g: 0.03, b: 0.02),
                highlightTint: FilmTint(r: 0.03, g: 0.02, b: -0.02),
                grain: 0.38, vignette: 0.45, bloom: 0.15
            )
        ),
        FilmPreset(
            id: "milkglass", name: "Milkglass", note: "Instant print, faded and creamy.", isPro: true,
            look: FilmLook(
                red: [0.12, 0.31, 0.53, 0.75, 0.93],
                green: [0.11, 0.30, 0.52, 0.74, 0.92],
                blue: [0.14, 0.31, 0.50, 0.70, 0.86],
                saturation: 0.82,
                shadowTint: FilmTint(r: -0.02, g: 0.02, b: 0.04),
                highlightTint: FilmTint(r: 0.03, g: 0.02, b: -0.02),
                grain: 0.2, vignette: 0.25, bloom: 0.1
            )
        ),
        FilmPreset(
            id: "peach160", name: "Peach 160", note: "Pastel, pink in the highlights.", isPro: true,
            look: FilmLook(
                red: [0.08, 0.31, 0.56, 0.79, 0.98],
                green: [0.06, 0.28, 0.52, 0.75, 0.95],
                blue: [0.08, 0.28, 0.51, 0.74, 0.94],
                saturation: 0.9,
                shadowTint: FilmTint(r: 0.01, g: 0.0, b: 0.02),
                highlightTint: FilmTint(r: 0.04, g: 0.0, b: 0.02),
                grain: 0.18, vignette: 0.12
            )
        ),
        FilmPreset(
            id: "nightbus800", name: "Nightbus 800", note: "Tungsten night, red glow.", isPro: true,
            look: FilmLook(
                red: [0.03, 0.24, 0.51, 0.79, 1.0],
                green: [0.04, 0.25, 0.50, 0.75, 0.96],
                blue: [0.09, 0.31, 0.55, 0.78, 0.97],
                saturation: 1.05,
                shadowTint: FilmTint(r: -0.03, g: 0.0, b: 0.05),
                highlightTint: FilmTint(r: 0.05, g: -0.01, b: -0.02),
                grain: 0.4, vignette: 0.3, bloom: 0.45
            )
        ),
        FilmPreset(
            id: "faded98", name: "Faded 98", note: "A shoebox print from 1998.", isPro: true,
            look: FilmLook(
                red: [0.14, 0.33, 0.55, 0.76, 0.93],
                green: [0.10, 0.29, 0.50, 0.71, 0.88],
                blue: [0.13, 0.30, 0.50, 0.70, 0.86],
                saturation: 0.72,
                shadowTint: FilmTint(r: 0.02, g: -0.01, b: 0.02),
                highlightTint: FilmTint(r: 0.03, g: 0.01, b: -0.03),
                grain: 0.3, vignette: 0.35
            )
        ),
        FilmPreset(
            id: "crossroad100", name: "Crossroad 100", note: "Cross-processed, loud colour.", isPro: true,
            look: FilmLook(
                red: [0.0, 0.20, 0.52, 0.85, 1.0],
                green: [0.02, 0.25, 0.55, 0.84, 1.0],
                blue: [0.12, 0.28, 0.46, 0.62, 0.78],
                saturation: 1.25,
                shadowTint: FilmTint(r: -0.02, g: 0.0, b: 0.06),
                highlightTint: FilmTint(r: 0.02, g: 0.04, b: -0.04),
                grain: 0.25, vignette: 0.3
            )
        ),
        FilmPreset(
            id: "sepiapost", name: "Sepia Post", note: "A warm old postcard.", isPro: true,
            look: FilmLook(
                red: [0.10, 0.34, 0.60, 0.83, 0.98],
                green: [0.07, 0.28, 0.52, 0.75, 0.92],
                blue: [0.04, 0.20, 0.40, 0.62, 0.80],
                mono: true, grain: 0.3, vignette: 0.4
            )
        ),
        FilmPreset(
            id: "mint125", name: "Mint 125", note: "Clean daylight, mint shadows.", isPro: true,
            look: FilmLook(
                red: [0.04, 0.26, 0.51, 0.77, 0.98],
                green: [0.06, 0.29, 0.54, 0.78, 0.98],
                blue: [0.06, 0.27, 0.51, 0.76, 0.96],
                saturation: 0.95,
                shadowTint: FilmTint(r: -0.03, g: 0.03, b: 0.01),
                highlightTint: FilmTint(r: 0.0, g: 0.01, b: 0.0),
                grain: 0.15, vignette: 0.1
            )
        ),
        FilmPreset(
            id: "dusk50", name: "Dusk 50", note: "Rich contrast, orange and teal.", isPro: true,
            look: FilmLook(
                red: [0.0, 0.21, 0.52, 0.82, 1.0],
                green: [0.01, 0.22, 0.50, 0.78, 0.98],
                blue: [0.05, 0.24, 0.47, 0.72, 0.92],
                saturation: 1.12,
                shadowTint: FilmTint(r: -0.04, g: 0.01, b: 0.04),
                highlightTint: FilmTint(r: 0.04, g: 0.01, b: -0.03),
                grain: 0.12, vignette: 0.25
            )
        ),
    ]

    /// The original first, then every film.
    static let withOriginal: [FilmPreset] = [original] + all

    static func preset(_ id: String) -> FilmPreset {
        withOriginal.first { $0.id == id } ?? original
    }
}
