import Foundation

/// A built-in list item before it is copied into SwiftData.
struct CatalogEntry: Sendable {
    let uid: String
    let name: String
    let symbol: String
}
