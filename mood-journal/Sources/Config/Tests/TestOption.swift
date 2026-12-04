import Foundation

/// A written answer. `value` counts toward a total; `key` toward a category.
struct TestOption: Hashable {
    let text: String
    var value: Int = 0
    var key: String?
}
