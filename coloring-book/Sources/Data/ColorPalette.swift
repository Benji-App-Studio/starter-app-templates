import Foundation

/// A named set of paints. Bundled ones come from `PaletteConfig`; the person's own are `CustomPalette` rows.
nonisolated struct ColorPalette: Identifiable, Hashable {
    let id: String
    let name: String
    let paints: [Paint]
    var isCustom = false
}
