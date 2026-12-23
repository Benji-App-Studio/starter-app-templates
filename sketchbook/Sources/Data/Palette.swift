import Foundation

/// A page of swatches under the canvas. Built-in palettes can be edited but not deleted.
struct Palette: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var colors: [UInt32]
    var isBuiltIn: Bool

    static let swatchCount = 9
}
