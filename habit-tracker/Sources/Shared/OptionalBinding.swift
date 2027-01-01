import SwiftUI

extension Binding {
    /// Shows `value` while the optional is empty; any change fills it.
    func or<Wrapped: Sendable>(_ value: Wrapped) -> Binding<Wrapped> where Value == Wrapped? {
        Binding<Wrapped> {
            wrappedValue ?? value
        } set: {
            wrappedValue = $0
        }
    }
}
