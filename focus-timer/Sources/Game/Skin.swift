import Foundation

/// A look for the pet. The default skin uses the posed art; the others show their own portrait.
struct Skin: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// Nil for the default skin, which is free and owned from the start.
    let price: Price?

    var isDefault: Bool { price == nil }
    var art: String { isDefault ? Pose.idle.art : "skin-\(id)" }
}
