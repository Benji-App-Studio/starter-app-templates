import SwiftUI

extension Binding {
    /// One element of an array by position that stays safe after the array shrinks: a row that is being
    /// removed reads `fallback` and its writes are dropped, instead of indexing past the end.
    func element<Element>(_ index: Int, fallback: Element) -> Binding<Element> where Value == [Element] {
        Binding<Element>(
            get: { index < wrappedValue.count ? wrappedValue[index] : fallback },
            set: { if index < wrappedValue.count { wrappedValue[index] = $0 } }
        )
    }
}
