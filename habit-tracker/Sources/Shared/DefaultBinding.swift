import SwiftUI

extension Binding {
    /// A non-optional view of an optional binding: reads `fallback` while nil, writes through.
    func withDefault<Wrapped: Sendable>(_ fallback: Wrapped) -> Binding<Wrapped> where Value == Wrapped? {
        Binding<Wrapped> {
            wrappedValue ?? fallback
        } set: { newValue in
            wrappedValue = newValue
        }
    }
}
