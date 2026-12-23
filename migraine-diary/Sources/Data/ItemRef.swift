import Foundation

/// A copy of a list item inside a record. Records keep their own copy, so renaming or hiding an item
/// later never changes what an old record says.
struct ItemRef: Codable, Hashable, Identifiable, Sendable {
    var uid: String
    var name: String
    var symbol: String

    var id: String { uid }
}
