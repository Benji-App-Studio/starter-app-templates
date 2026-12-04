import Foundation

/// A short illustrated story: a title and two or three pages of a sentence or two each.
struct Tip: Identifiable, Sendable {
    let id: String
    let category: TipCategory
    let title: String
    let pages: [String]
    /// One of the `tip-*` images in `Assets.xcassets/Art`.
    let art: String
    /// 0xRRGGBB page background, matched to the art.
    let tint: UInt32
}
