import Foundation

/// A bundled page of line art.
struct ColoringPage: Identifiable, Hashable {
    /// Also the PNG's name in the bundle, e.g. "mandalas-1".
    let id: String
    let title: String
    let categoryID: String
    /// Free pages open without a subscription.
    let isFree: Bool

    /// Page ids for works that are not from the library.
    static let importedID = "imported"
    static let blankID = "blank"
}
