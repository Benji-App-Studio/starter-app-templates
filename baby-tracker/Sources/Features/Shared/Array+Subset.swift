import Foundation

extension Array where Element == String {
    /// The elements that belong to `group`, writable: setting it replaces just those elements.
    /// Lets one stored tag list back several chip groups.
    subscript(subset group: [String]) -> [String] {
        get { filter { group.contains($0) } }
        set {
            removeAll { group.contains($0) }
            append(contentsOf: newValue)
        }
    }
}
