import Foundation

extension Set {
    /// Membership as a writable flag, so a Toggle can add or remove one element.
    subscript(contains element: Element) -> Bool {
        get { contains(element) }
        set {
            if newValue { insert(element) } else { remove(element) }
        }
    }
}
