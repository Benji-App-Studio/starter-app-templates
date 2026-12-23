import Foundation

/// The swatch being mixed: which palette, which slot, and its colour when the mixer opened.
struct SwatchRef: Identifiable {
    let paletteID: String
    let index: Int
    let color: UInt32

    var id: String { "\(paletteID)-\(index)" }
}
