import Foundation

/// Opens a titled list of classes, like "All new" or "For your running".
struct ClassListRoute: Hashable {
    let title: String
    let classIDs: [String]
}
