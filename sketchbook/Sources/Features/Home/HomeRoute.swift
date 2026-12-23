import Foundation

/// Screens pushed from Home.
enum HomeRoute: Hashable {
    case journal(UUID)
    case workbooks
    case howTo
}
