import Foundation

/// A collection in the library: a theme with a painted cover and its pages.
struct PageCategory: Identifiable, Hashable {
    let id: String
    let title: String
    /// One or two sentences for the collection card on Home.
    let blurb: String
    /// Colors of the header behind the cover on the collection sheet, as 0xRRGGBB.
    let tint: [UInt32]
    let pages: [ColoringPage]

    /// The painted cover in the asset catalog.
    var coverName: String { "cover-\(id)" }
}
