import SwiftUI

extension Binding where Value == Bool {
    /// True while `optional` holds a value; setting false clears it. For alerts driven by an optional.
    init<Wrapped: Sendable>(isPresented optional: Binding<Wrapped?>) {
        self.init {
            optional.wrappedValue != nil
        } set: { isPresented in
            if !isPresented { optional.wrappedValue = nil }
        }
    }
}
