import Foundation

enum CardBackground: Hashable {
    /// An image set in the asset catalog, with a "-thumb" twin for grids.
    case image(String)
    /// Top to bottom, as 0xRRGGBB.
    case gradient([UInt32])
}
