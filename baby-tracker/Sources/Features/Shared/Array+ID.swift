import Foundation

extension Array where Element: Identifiable & Hashable {
    /// An element looked up by id, so a row's binding stays valid while another row is removed.
    /// Reads `fallback` for an id that is gone; writes to a missing id are dropped.
    subscript(id id: Element.ID, fallback fallback: Element) -> Element {
        get { first { $0.id == id } ?? fallback }
        set {
            if let index = firstIndex(where: { $0.id == id }) { self[index] = newValue }
        }
    }
}
